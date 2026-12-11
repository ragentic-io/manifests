defmodule ManifestsWeb.FaroController do
  @moduledoc """
  Browser telemetry (the Faro SDK: page views, web vitals, errors, sessions)
  on the registry's own origin, `POST /faro/collect`, handed to the Grafana
  Alloy Faro receiver in the cluster (`FARO_UPSTREAM`). Same origin means no
  CORS and no collector exposed to the internet. Without `FARO_UPSTREAM` it
  answers 404 and the page sends nothing further.
  """

  use ManifestsWeb, :controller

  require Logger

  def collect(conn, _params) do
    case Application.get_env(:manifests, :faro_upstream) do
      upstream when is_binary(upstream) and upstream != "" ->
        req =
          Keyword.merge(
            [
              url: upstream,
              json: conn.body_params,
              headers: forward_headers(conn),
              receive_timeout: 5_000,
              retry: false
            ],
            Application.get_env(:manifests, :faro_req_options, [])
          )

        case Req.post(req) do
          {:ok, %{status: status}} when status in 200..299 ->
            send_resp(conn, 202, "")

          {:ok, %{status: status}} ->
            send_resp(conn, status, "")

          {:error, error} ->
            Logger.debug("faro: upstream unreachable: #{Exception.message(error)}")
            send_resp(conn, 503, "")
        end

      _ ->
        send_resp(conn, 404, "")
    end
  end

  # the browser's own identity reaches the receiver as if it had called it directly
  defp forward_headers(conn) do
    for h <- ["user-agent", "x-faro-session-id"], v <- get_req_header(conn, h), do: {h, v}
  end
end
