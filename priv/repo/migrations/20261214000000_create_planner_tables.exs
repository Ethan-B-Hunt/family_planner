defmodule FamilyPlanner.Repo.Migrations.CreatePlannerTables do
  use Ecto.Migration

  def change do
    create table(:events) do
      add :title, :string, null: false
      add :date, :date, null: false
      add :time, :time
      add :notes, :text

      timestamps(type: :utc_datetime)
    end

    create index(:events, [:date])

    create table(:todos) do
      add :title, :string, null: false
      add :done, :boolean, default: false, null: false

      timestamps(type: :utc_datetime)
    end

    create table(:grocery_items) do
      add :name, :string, null: false
      add :quantity, :string
      add :bought, :boolean, default: false, null: false

      timestamps(type: :utc_datetime)
    end

    create table(:dinners) do
      add :date, :date, null: false
      add :meal, :string, null: false

      timestamps(type: :utc_datetime)
    end

    # only one dinner per day
    create unique_index(:dinners, [:date])
  end
end
