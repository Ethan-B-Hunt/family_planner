defmodule FamilyPlanner.Planner.Todo do
  use Ecto.Schema
  import Ecto.Changeset

  schema "todos" do
    field :title, :string
    field :done, :boolean, default: false

    timestamps(type: :utc_datetime)
  end

  def changeset(todo, attrs) do
    todo
    |> cast(attrs, [:title, :done])
    |> update_change(:title, &trim/1)
    |> validate_required([:title])
    |> validate_length(:title, max: 200)
  end

  defp trim(nil), do: nil
  defp trim(text), do: String.trim(text)
end
