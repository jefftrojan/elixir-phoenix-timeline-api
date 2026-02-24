defmodule DaysUntilHolidayCalculator.HolidaysFixtures do
  @moduledoc false

  alias DaysUntilHolidayCalculator.Holidays

  def holiday_lookup_fixture(attrs \\ %{}) do
    attrs =
      Enum.into(attrs, %{
        holiday_name: "New Year's Day",
        holiday_date: ~D[2026-01-01],
        days_until: 42
      })

    {:ok, lookup} = Holidays.create_lookup(attrs)
    lookup
  end
end
