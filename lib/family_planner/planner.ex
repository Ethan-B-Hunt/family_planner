defmodule FamilyPlanner.Planner do
  @moduledoc """
  Everything the planner saves: calendar events, to-dos, groceries and dinners.
  """

  import Ecto.Query, warn: false

  alias FamilyPlanner.Repo
  alias FamilyPlanner.Planner.{Dinner, Event, GroceryItem, Todo}

  @doc "Today's date in the computer's local time zone."
  def today, do: NaiveDateTime.local_now() |> NaiveDateTime.to_date()

  ## Events

  def list_events_between(%Date{} = first, %Date{} = last) do
    Event
    |> where([e], e.date >= ^first and e.date <= ^last)
    |> order_by([e], asc: e.date, asc: e.time, asc: e.id)
    |> Repo.all()
  end

  def list_events_on(%Date{} = date), do: list_events_between(date, date)

  def get_event!(id), do: Repo.get!(Event, id)

  def create_event(attrs) do
    %Event{}
    |> Event.changeset(attrs)
    |> Repo.insert()
  end

  def delete_event(%Event{} = event), do: Repo.delete(event)

  ## To-dos

  def list_todos do
    Todo
    |> order_by([t], asc: t.done, asc: t.id)
    |> Repo.all()
  end

  def get_todo!(id), do: Repo.get!(Todo, id)

  def create_todo(attrs) do
    %Todo{}
    |> Todo.changeset(attrs)
    |> Repo.insert()
  end

  def toggle_todo(%Todo{} = todo) do
    todo
    |> Todo.changeset(%{done: !todo.done})
    |> Repo.update()
  end

  def delete_todo(%Todo{} = todo), do: Repo.delete(todo)

  def clear_done_todos do
    Todo
    |> where([t], t.done == true)
    |> Repo.delete_all()
  end

  ## Groceries

  def list_grocery_items do
    GroceryItem
    |> order_by([g], asc: g.bought, asc: g.id)
    |> Repo.all()
  end

  def get_grocery_item!(id), do: Repo.get!(GroceryItem, id)

  def create_grocery_item(attrs) do
    %GroceryItem{}
    |> GroceryItem.changeset(attrs)
    |> Repo.insert()
  end

  def toggle_grocery_item(%GroceryItem{} = item) do
    item
    |> GroceryItem.changeset(%{bought: !item.bought})
    |> Repo.update()
  end

  def delete_grocery_item(%GroceryItem{} = item), do: Repo.delete(item)

  def clear_bought_items do
    GroceryItem
    |> where([g], g.bought == true)
    |> Repo.delete_all()
  end

  ## Dinners

  def list_dinners_between(%Date{} = first, %Date{} = last) do
    Dinner
    |> where([d], d.date >= ^first and d.date <= ^last)
    |> order_by([d], asc: d.date)
    |> Repo.all()
  end

  @doc "Dinners between two dates as a map of date => dinner."
  def dinners_by_date(%Date{} = first, %Date{} = last) do
    first
    |> list_dinners_between(last)
    |> Map.new(fn dinner -> {dinner.date, dinner} end)
  end

  def get_dinner_on(%Date{} = date), do: Repo.get_by(Dinner, date: date)

  @doc """
  Sets the dinner for a day. A blank meal removes that day's dinner.
  """
  def set_dinner(%Date{} = date, meal) do
    meal = String.trim(meal || "")

    case {get_dinner_on(date), meal} do
      {nil, ""} ->
        {:ok, nil}

      {%Dinner{} = dinner, ""} ->
        with {:ok, _} <- Repo.delete(dinner), do: {:ok, nil}

      {nil, meal} ->
        %Dinner{}
        |> Dinner.changeset(%{date: date, meal: meal})
        |> Repo.insert()

      {%Dinner{} = dinner, meal} ->
        dinner
        |> Dinner.changeset(%{meal: meal})
        |> Repo.update()
    end
  end
end
