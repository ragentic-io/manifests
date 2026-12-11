defmodule ManifestsWeb.Plugs.AccessLog do
  @moduledoc """
  One JSON line per request for the sites dashboard in ragentic's LGTM stack
  (ragentic: deploy/observability, docs/static-sites.md "Telemetry").

  The fields match the static sites' nginx log: "access" first, the client
  address last in "visitor". Grafana Alloy keeps only these lines and swaps
  the address for a salted daily hash before anything is stored, so the raw
  IP never reaches Loki. Behind the Cloudflare tunnel the client is
  `cf-connecting-ip`; otherwise it is the peer.
  """

  @behaviour Plug

  require Logger

  @site "manifests.ragentic.io"

  @impl true
  def init(opts), do: opts

  @impl true
  def call(conn, _opts) do
    started = System.monotonic_time()

    Plug.Conn.register_before_send(conn, fn conn ->
      Logger.info(fn -> line(conn, started) end)
      conn
    end)
  end

  @doc false
  def line(conn, started) do
    elapsed = System.monotonic_time() - started

    # key order is part of the format: Alloy matches `{"access":` and `"visitor":"…"`
    Jason.encode_to_iodata!(
      Jason.OrderedObject.new(
        access: "phoenix",
        t: DateTime.utc_now() |> DateTime.truncate(:second) |> DateTime.to_iso8601(),
        site: @site,
        method: conn.method,
        path: conn.request_path,
        status: conn.status,
        bytes: body_bytes(conn),
        rt: Float.round(System.convert_time_unit(elapsed, :native, :microsecond) / 1_000_000, 3),
        referer: header(conn, "referer"),
        ua: header(conn, "user-agent"),
        country: header(conn, "cf-ipcountry"),
        visitor: client_ip(conn)
      )
    )
  end

  defp header(conn, name) do
    case Plug.Conn.get_req_header(conn, name) do
      [value | _] -> value
      [] -> ""
    end
  end

  defp client_ip(conn) do
    case header(conn, "cf-connecting-ip") do
      "" -> conn.remote_ip |> :inet.ntoa() |> to_string()
      ip -> ip
    end
  end

  defp body_bytes(%{resp_body: body}) when is_binary(body) or is_list(body),
    do: IO.iodata_length(body)

  defp body_bytes(_conn), do: 0
end
