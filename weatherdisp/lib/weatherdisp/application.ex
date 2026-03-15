defmodule Weatherdisp.Application do
  use Application

  @impl true
  def start(_type, _args),
    do: Weatherdisp.Supervisor.start_link []
end
