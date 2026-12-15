defmodule FamilyPlanner.Planner.GroceryItem do
  use Ecto.Schema
  import Ecto.Changeset

  schema "grocery_items" do
    field :name, :string
    field :quantity, :string
    field :bought, :boolean, default: false

    timestamps(type: :utc_datetime)
  end

  def changeset(item, attrs) do
    item
    |> cast(attrs, [:name, :quantity, :bought])
    |> update_change(:name, &trim/1)
    |> update_change(:quantity, &trim/1)
    |> validate_required([:name])
    |> validate_length(:name, max: 200)
  end

  defp trim(nil), do: nil
  defp trim(text), do: String.trim(text)
end
