defmodule ManifestsWeb.FaroControllerTest do
  # changes application env
  use ManifestsWeb.ConnCase, async: false

  setup do
    on_exit(fn ->
      Application.delete_env(:manifests, :faro_upstream)
      Application.delete_env(:manifests, :faro_req_options)
    end)
  end

  test "without FARO_UPSTREAM /faro/collect is 404", %{conn: conn} do
    Application.delete_env(:manifests, :faro_upstream)
    assert conn |> post("/faro/collect", %{"meta" => %{}}) |> response(404)
  end

  test "hands the browser's payload to the Faro receiver", %{conn: conn} do
    Application.put_env(:manifests, :faro_upstream, "http://alloy.test/collect")
    Application.put_env(:manifests, :faro_req_options, plug: {Req.Test, __MODULE__})
    test = self()

    Req.Test.stub(__MODULE__, fn upstream ->
      {:ok, body, upstream} = Plug.Conn.read_body(upstream)

      send(
        test,
        {:forwarded, upstream.request_path, Jason.decode!(body),
         Plug.Conn.get_req_header(upstream, "user-agent")}
      )

      Plug.Conn.send_resp(upstream, 202, "")
    end)

    payload = %{
      "events" => [%{"name" => "page_view"}],
      "meta" => %{"app" => %{"name" => "manifests.ragentic.io"}}
    }

    conn =
      conn
      |> put_req_header("user-agent", "Mozilla/5.0 Firefox/133")
      |> put_req_header("content-type", "application/json")
      |> post("/faro/collect", Jason.encode!(payload))

    assert response(conn, 202)
    assert_received {:forwarded, "/collect", ^payload, ["Mozilla/5.0 Firefox/133"]}
  end

  test "an unreachable receiver is 503", %{conn: conn} do
    Application.put_env(:manifests, :faro_upstream, "http://alloy.test/collect")
    Application.put_env(:manifests, :faro_req_options, plug: {Req.Test, __MODULE__})
    Req.Test.stub(__MODULE__, &Req.Test.transport_error(&1, :econnrefused))

    conn =
      conn
      |> put_req_header("content-type", "application/json")
      |> post("/faro/collect", "{}")

    assert response(conn, 503)
  end
end
