defmodule ManifestsWeb.ApplicationRetiredError do
  @moduledoc false
  defexception message: "This application has been retired.", plug_status: 404
end
