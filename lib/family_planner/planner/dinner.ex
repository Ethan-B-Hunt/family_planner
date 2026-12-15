defmodule FamilyPlanner.Planner.Dinner do
  use Ecto.Schema
  import Ecto.Changeset

  schema "dinners" do
    field :date, :date
    field :meal, :string

    timestamps(type: :utc_datetime)
  end

  def changeset(dinner, attrs) do
    dinner
    |> cast(attrs, [:date, :meal])
    |> validate_required([:date, :meal])
    |> validate_length(:meal, max: 200)
    |> unique_constraint(:date)
  end
end
