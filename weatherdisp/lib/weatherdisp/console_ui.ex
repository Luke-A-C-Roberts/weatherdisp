defmodule Weatherdisp.ConsoleUI do
  use GenServer

  @name __MODULE__
  @init_state %{data: nil}
  @refresh_time 1_000

  @clear "\e[H\e[2J"

  def start_link(_),
    do: GenServer.start_link(__MODULE__, @init_state, name: @name)

  def init(state) do
    schedule_refresh()
    {:ok, state}
  end

  def handle_cast({:new_data, data}, state),
    do: {:noreply, %{state | data: data}}

  def handle_info(:refresh, state) do
    render(state)
    schedule_refresh()
    {:noreply, state}
  end

  defp schedule_refresh,
    do: Process.send_after(self(), :refresh, @refresh_time)

  defp render(%{data: data}) do
    if data != nil do
      temperature = "#{data.current.temperature_2m}#{data.current_units.temperature_2m}"

      string = """
      =============================
      Temperature: #{temperature}
      =============================
      """

      IO.write(@clear)
      IO.puts(string)
    end
  end

end
