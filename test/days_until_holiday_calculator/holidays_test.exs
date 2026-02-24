defmodule DaysUntilHolidayCalculator.HolidaysTest do
  use DaysUntilHolidayCalculator.DataCase

  import DaysUntilHolidayCalculator.HolidaysFixtures

  alias DaysUntilHolidayCalculator.Holidays

  describe "create_lookup/1 and list_lookups/0" do
    test "persists a holiday lookup and returns newest-first history" do
      older_lookup = holiday_lookup_fixture(%{holiday_name: "Independence Day"})

      {:ok, newer_lookup} =
        Holidays.create_lookup(%{
          holiday_name: "Christmas Day",
          holiday_date: ~D[2026-12-25],
          days_until: 200
        })

      assert [first, second] = Holidays.list_lookups()
      assert first.id == newer_lookup.id
      assert second.id == older_lookup.id
    end
  end

  describe "days_until/2" do
    test "returns positive and negative deltas correctly" do
      assert Holidays.days_until(~D[2026-12-25], ~D[2026-12-20]) == 5
      assert Holidays.days_until(~D[2026-01-01], ~D[2026-01-10]) == -9
    end
  end
end
