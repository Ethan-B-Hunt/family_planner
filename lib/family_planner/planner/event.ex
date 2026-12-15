defmodule FamilyPlanner.Planner.Event do
  use Ecto.Schema
  import Ecto.Changeset

  schema "events" do
    field :title, :string
    field :date, :date
    field :time, :time
    field :notes, :string

    timestamps(type: :utc_datetime)
  end

  def changeset(event, attrs) do
    event
    |> cast(fix_time(attrs), [:title, :date, :time, :notes])
    |> update_change(:title, &trim/1)
    |> validate_required([:title, :date])
    |> validate_length(:title, max: 200)
  end

  # The browser's time input sends "14:30", so add seconds to make "14:30:00"
  defp fix_time(%{"time" => <<_::binary-size(2), ":", _::binary-size(2)>> = time} = attrs),
    do: Map.put(attrs, "time", time <> ":00")

  defp fix_time(attrs), do: attrs

  defp trim(nil), do: nil
  defp trim(text), do: String.trim(text)
end
