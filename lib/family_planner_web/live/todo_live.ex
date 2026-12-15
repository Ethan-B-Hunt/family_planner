defmodule FamilyPlannerWeb.TodoLive do
  use FamilyPlannerWeb, :live_view

  import FamilyPlannerWeb.PlannerComponents

  alias FamilyPlanner.Planner

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(page_title: "To-Do", form_key: 0, error: nil)
     |> load_todos()}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <.planner_page active={:todos}>
      <div class="mx-auto max-w-xl">
        <h1 class="text-xl font-semibold">To-Do</h1>
        <p class="text-sm text-gray-500"><%= @left %> left to do</p>

        <form id={"todo-form-#{@form_key}"} phx-submit="add" class="mt-4 flex gap-2">
          <input
            type="text"
            name="title"
            placeholder="What needs to get done?"
            required
            autofocus
            class={input_class()}
          />
          <button class={button_class()}>Add</button>
        </form>
        <p :if={@error} class="mt-2 text-sm text-red-600"><%= @error %></p>

        <p :if={@todos == []} class="mt-6 text-center text-sm text-gray-500">
          All caught up!
        </p>

        <ul class="mt-4 space-y-2">
          <li
            :for={todo <- @todos}
            class="flex items-center gap-3 rounded-md border border-gray-200 p-2"
          >
            <.check_button
              checked={todo.done}
              phx-click="toggle"
              phx-value-id={todo.id}
              aria-label="Mark done"
            />
            <span class={["flex-1", todo.done && "text-gray-400 line-through"]}>
              <%= todo.title %>
            </span>
            <button
              phx-click="delete"
              phx-value-id={todo.id}
              class="px-2 text-lg text-gray-400 hover:text-red-600"
              aria-label="Delete"
            >
              &times;
            </button>
          </li>
        </ul>

        <button
          :if={Enum.any?(@todos, & &1.done)}
          phx-click="clear_done"
          class="mt-4 text-sm text-gray-500 hover:text-red-600 hover:underline"
        >
          Clear finished items
        </button>
      </div>
    </.planner_page>
    """
  end

  @impl true
  def handle_event("add", %{"title" => title}, socket) do
    case Planner.create_todo(%{title: title}) do
      {:ok, _todo} ->
        {:noreply,
         socket
         |> assign(error: nil, form_key: socket.assigns.form_key + 1)
         |> load_todos()}

      {:error, changeset} ->
        {:noreply, assign(socket, error: error_text(changeset))}
    end
  end

  def handle_event("toggle", %{"id" => id}, socket) do
    id |> Planner.get_todo!() |> Planner.toggle_todo()
    {:noreply, load_todos(socket)}
  end

  def handle_event("delete", %{"id" => id}, socket) do
    id |> Planner.get_todo!() |> Planner.delete_todo()
    {:noreply, load_todos(socket)}
  end

  def handle_event("clear_done", _params, socket) do
    Planner.clear_done_todos()
    {:noreply, load_todos(socket)}
  end

  defp load_todos(socket) do
    todos = Planner.list_todos()
    assign(socket, todos: todos, left: Enum.count(todos, &(!&1.done)))
  end
end
