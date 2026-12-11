defmodule ManifestsWeb.Plugs.AccessLogTest do
  use ManifestsWeb.ConnCase, async: true

  alias ManifestsWeb.Plugs.AccessLog

  test "a request becomes one JSON line in the static sites' format, client from cf-connecting-ip",
       %{
         conn: conn
       } do
    conn =
      conn
      |> put_req_header("user-agent", "Mozilla/5.0 Firefox/133")
      |> put_req_header("referer", "https://ragentic.io/")
      |> put_req_header("cf-connecting-ip", "203.0.113.9")
      |> put_req_header("cf-ipcountry", "NZ")
      |> get("/healthz")

    line = conn |> AccessLog.line(System.monotonic_time()) |> IO.iodata_to_binary()

    # Alloy keys on the first and last fields (ragentic deploy/observability/alloy/access.alloy)
    assert line =~ ~r/^\{"access":"phoenix",/
    assert line =~ ~r/"visitor":"203\.0\.113\.9"\}$/

    assert %{
             "site" => "manifests.ragentic.io",
             "method" => "GET",
             "path" => "/healthz",
             "status" => 200,
             "referer" => "https://ragentic.io/",
             "ua" => "Mozilla/5.0 Firefox/133",
             "country" => "NZ"
           } = Jason.decode!(line)
  end

  test "without cf-connecting-ip the client is the peer", %{conn: conn} do
    conn = get(conn, "/healthz")
    line = conn |> AccessLog.line(System.monotonic_time()) |> IO.iodata_to_binary()
    assert %{"visitor" => "127.0.0.1", "ua" => "", "country" => ""} = Jason.decode!(line)
  end
end
