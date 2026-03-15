defmodule Weatherdisp.Supervisor do
  use Supervisor

  @name __MODULE__

  def start_link(init_arg) when is_list(init_arg),
    do: Supervisor.start_link(__MODULE__, init_arg, name: @name)

  @impl true
  def init(_init_arg) do
    children = [
      Weatherdisp.WebAPI,
      Weatherdisp.ConsoleUI,
      {Task, &Weatherdisp.ConsoleInput.start_link/0}
    ]

    Supervisor.init(children, strategy: :one_for_one)
  end
end
