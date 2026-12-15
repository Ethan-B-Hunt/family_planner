defmodule FamilyPlannerWeb.GroceryLive do
  use FamilyPlannerWeb, :live_view

  import FamilyPlannerWeb.PlannerComponents

  alias FamilyPlanner.Planner

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(page_title: "Groceries", form_key: 0, error: nil)
     |> load_items()}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <.planner_page active={:groceries}>
      <div class="mx-auto max-w-xl">
        <h1 class="text-xl font-semibold">Grocery List</h1>
        <p class="text-sm text-gray-500"><%= @left %> items left to get</p>

        <form id={"grocery-form-#{@form_key}"} phx-submit="add" class="mt-4 flex gap-2">
          <input
            type="text"
            name="item[name]"
            placeholder="What do we need?"
            required
            autofocus
            class={input_class()}
          />
          <input
            type="text"
            name="item[quantity]"
            placeholder="How many?"
            class={[input_class(), "max-w-[8rem]"]}
          />
          <button class={button_class()}>Add</button>
        </form>
        <p :if={@error} class="mt-2 text-sm text-red-600"><%= @error %></p>

        <p :if={@items == []} class="mt-6 text-center text-sm text-gray-500">
          The list is empty.
        </p>

        <ul class="mt-4 space-y-2">
          <li
            :for={item <- @items}
            class="flex items-center gap-3 rounded-md border border-gray-200 p-2"
          >
            <.check_button
              checked={item.bought}
              phx-click="toggle"
              phx-value-id={item.id}
              aria-label="Got it"
            />
            <span class={["flex-1", item.bought && "text-gray-400 line-through"]}>
              <%= item.name %>
              <span :if={item.quantity} class="text-sm text-gray-500">(<%= item.quantity %>)</span>
            </span>
            <button
              phx-click="delete"
              phx-value-id={item.id}
              class="px-2 text-lg text-gray-400 hover:text-red-600"
              aria-label="Delete"
            >
              &times;
            </button>
          </li>
        </ul>

        <button
          :if={Enum.any?(@items, & &1.bought)}
          phx-click="clear_bought"
          class="mt-4 text-sm text-gray-500 hover:text-red-600 hover:underline"
        >
          Clear checked-off items
        </button>
      </div>
    </.planner_page>
    """
  end

  @impl true
  def handle_event("add", %{"item" => params}, socket) do
    case Planner.create_grocery_item(params) do
      {:ok, _item} ->
        {:noreply,
         socket
         |> assign(error: nil, form_key: socket.assigns.form_key + 1)
         |> load_items()}

      {:error, changeset} ->
        {:noreply, assign(socket, error: error_text(changeset))}
    end
  end

  def handle_event("toggle", %{"id" => id}, socket) do
    id |> Planner.get_grocery_item!() |> Planner.toggle_grocery_item()
    {:noreply, load_items(socket)}
  end

  def handle_event("delete", %{"id" => id}, socket) do
    id |> Planner.get_grocery_item!() |> Planner.delete_grocery_item()
    {:noreply, load_items(socket)}
  end

  def handle_event("clear_bought", _params, socket) do
    Planner.clear_bought_items()
    {:noreply, load_items(socket)}
  end

  defp load_items(socket) do
    items = Planner.list_grocery_items()
    assign(socket, items: items, left: Enum.count(items, &(!&1.bought)))
  end
end
