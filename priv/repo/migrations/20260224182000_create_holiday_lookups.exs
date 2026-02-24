defmodule DaysUntilHolidayCalculator.Repo.Migrations.CreateHolidayLookups do
  use Ecto.Migration

  def change do
    create table(:holiday_lookups) do
      add :holiday_name, :string, null: false
      add :holiday_date, :date, null: false
      add :days_until, :integer, null: false

      timestamps(type: :utc_datetime_usec)
    end

    create index(:holiday_lookups, [:inserted_at])
  end
end
