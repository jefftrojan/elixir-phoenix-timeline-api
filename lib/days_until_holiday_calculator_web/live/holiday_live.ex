defmodule DaysUntilHolidayCalculatorWeb.HolidayLive do
  use DaysUntilHolidayCalculatorWeb, :live_view

  alias DaysUntilHolidayCalculator.Holidays

  @impl true
  def mount(_params, _session, socket) do
    today = Date.utc_today()

    {holidays, holiday_error} =
      case Holidays.list_us_holidays(today.year) do
        {:ok, holidays} -> {holidays, nil}
        {:error, reason} -> {[], reason}
      end

    {:ok,
     assign(socket,
       today: today,
       holidays: holidays,
       holiday_error: holiday_error,
       selected_holiday_date: nil,
       result: nil,
       history: Holidays.list_lookups()
     )}
  end

  @impl true
  def handle_event("calculate", %{"holiday_date" => holiday_date_param}, socket) do
    with {:ok, holiday_date} <- parse_date_param(holiday_date_param),
         holiday when not is_nil(holiday) <- find_holiday(socket.assigns.holidays, holiday_date),
         days_until <- Holidays.days_until(holiday.date, socket.assigns.today),
         {:ok, lookup} <-
           Holidays.create_lookup(%{
             holiday_name: holiday.name,
             holiday_date: holiday.date,
             days_until: days_until
           }) do
      {:noreply,
       assign(socket,
         selected_holiday_date: Date.to_iso8601(holiday.date),
         result: %{holiday_name: holiday.name, holiday_date: holiday.date, days_until: days_until},
         history: [lookup | socket.assigns.history]
       )}
    else
      {:error, :invalid_date} ->
        {:noreply, put_flash(socket, :error, "Please select a holiday before calculating.")}

      nil ->
        {:noreply, put_flash(socket, :error, "Selected holiday could not be found.")}

      {:error, %Ecto.Changeset{}} ->
        {:noreply, put_flash(socket, :error, "Failed to save lookup. Please try again.")}
    end
  end

  defp parse_date_param(date_param) when is_binary(date_param) and byte_size(date_param) > 0 do
    case Date.from_iso8601(date_param) do
      {:ok, date} -> {:ok, date}
      {:error, _} -> {:error, :invalid_date}
    end
  end

  defp parse_date_param(_), do: {:error, :invalid_date}

  defp find_holiday(holidays, holiday_date) do
    Enum.find(holidays, &(&1.date == holiday_date))
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="mx-auto max-w-4xl px-4 py-10 sm:px-6 lg:px-8">
      <h1 class="text-3xl font-semibold tracking-tight">Days Until Holiday Calculator</h1>
      <p class="mt-2 text-sm text-base-content/75">
        Select a US holiday and calculate how many days remain from today.
      </p>

      <Layouts.flash_group flash={@flash} />

      <div :if={@holiday_error} role="alert" class="alert alert-error mt-6">
        <span>Unable to load holidays right now: {@holiday_error}</span>
      </div>

      <.form
        for={%{}}
        as={:holiday_lookup}
        phx-submit="calculate"
        class="mt-6 space-y-4 rounded-box border p-6"
      >
        <div>
          <label for="holiday_lookup_holiday_date" class="label">
            <span class="label-text font-medium">Holiday</span>
          </label>
          <select
            id="holiday_lookup_holiday_date"
            name="holiday_date"
            class="select select-bordered w-full"
            disabled={@holidays == []}
          >
            <option value="">Select a holiday</option>
            <%= for holiday <- @holidays do %>
              <option
                value={Date.to_iso8601(holiday.date)}
                selected={Date.to_iso8601(holiday.date) == @selected_holiday_date}
              >
                {holiday.name} ({Date.to_iso8601(holiday.date)})
              </option>
            <% end %>
          </select>
        </div>

        <button type="submit" class="btn btn-primary" disabled={@holidays == []}>
          Calculate
        </button>
      </.form>

      <div :if={@result} class="mt-6 rounded-box border border-primary/30 bg-primary/10 p-4">
        <p class="font-medium">{@result.holiday_name}</p>
        <p class="mt-1 text-sm">
          Date: {Date.to_iso8601(@result.holiday_date)} | Days until: {@result.days_until}
        </p>
      </div>

      <section class="mt-10">
        <h2 class="text-xl font-semibold">Lookup History</h2>
        <div class="mt-3 overflow-x-auto rounded-box border">
          <table class="table w-full">
            <thead>
              <tr>
                <th>Holiday</th>
                <th>Date</th>
                <th>Days Until</th>
                <th>Looked Up At</th>
              </tr>
            </thead>
            <tbody>
              <tr :if={@history == []}>
                <td colspan="4" class="text-center text-base-content/70">No lookups yet.</td>
              </tr>
              <tr :for={lookup <- @history}>
                <td>{lookup.holiday_name}</td>
                <td>{Date.to_iso8601(lookup.holiday_date)}</td>
                <td>{lookup.days_until}</td>
                <td>{Calendar.strftime(lookup.inserted_at, "%Y-%m-%d %H:%M:%S UTC")}</td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>
    </div>
    """
  end
end
