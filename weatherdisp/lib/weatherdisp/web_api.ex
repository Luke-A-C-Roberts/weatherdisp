defmodule Weatherdisp.WebAPI do
  use GenServer

  @name __MODULE__
  @init_state %{retries: 0, data: nil}
  @max_retries 3
  @endpoint "https://api.open-meteo.com/v1/forecast?latitude=52.52&longitude=13.41&current=temperature_2m,relative_humidity_2m"

  def start_link(_),
    do: GenServer.start_link(__MODULE__, @init_state, name: @name)

  @impl true
  def init(state) do
    with :ok <- :inets.start, :ok <- :ssl.start do
      send(self(), :work)
      {:ok, state}
    else
      {:error, reason} -> {:error, reason}
    end
  end

  @impl true
  def terminate(_reason, _state) do
    :ssl.stop
    :inets.stop
  end

  @impl true
  def handle_info(:work, state) do
    {success, out} = update(state)

    state = case success do

      :ok ->
        schedule_work(:timer.minutes(2))
        Map.replace(out, :retries, 0)

      :error ->
        if Map.fetch(state, :retries) < @max_retries do
          schedule_work(:timer.seconds(5))
          Map.update(state, :retries, 0, &(&1 + 1))
        else
          raise Weatherdisp.ConnectionError

      end
    end

    with {:ok, data} <- Map.fetch(state, :data) do
      GenServer.cast(Weatherdisp.ConsoleUI, {:new_data, data})
    else
      :error -> {:stop, "Tried to fetch :data for cast, couldn't find it."}
    end

    {:noreply, state}
  end

  defp update(state) do
    with response <- :httpc.request(:get, {@endpoint, []}, [], []),
      {:ok, {{_, 200, _}, _, body}} <- response,
      {:ok, json} <- body |> to_string |> JSON.decode,
      {:ok, data} <- Weatherdisp.CurrentWeather.from_json(json),
      state <- Map.replace(state, :data, data)
    do
      {:ok, state}
    else
      {:error, errval} -> {:error, errval}
    end
  end

  defp schedule_work(time),
    do: Process.send_after(self(), :work, time)
end
