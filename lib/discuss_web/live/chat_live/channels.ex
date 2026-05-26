defmodule DiscussWeb.ChatLive.Channels do
  use DiscussWeb, :live_view


  @impl true
  def render(assigns) do
  ~H"""
  <div class="h-full flex bg-gray-950 text-white">

    <!-- LEFT SIDEBAR (Channels) -->
    <aside class="w-64 border-r border-gray-800 flex flex-col bg-gray-950">
      <div class="px-4 py-3 font-bold text-gray-200 border-b border-gray-800">
        Channels
      </div>

      <ul class="flex-1 overflow-y-auto p-3 space-y-0">
        <li class="px-3 py-2 rounded-md text-purple-300 hover:bg-gray-800 transition">
          <.link navigate={~p"/chat/new"}>Create channel</.link>
        </li>

        <li :for={room <- @rooms}
            class="px-3 py-2 rounded-md text-gray-300 hover:bg-gray-800 transition">
          <.link navigate={~p"/chat/#{room.id}"}>
            # <%= room.title %>
          </.link>
        </li>
      </ul>
    </aside>

    <!-- CENTER CHAT -->
    <section class="flex flex-col flex-1">

      <!-- HEADER -->
      <div class="h-14 px-4 flex items-center border-b border-gray-800 bg-gray-950">
        <span class="font-semibold text-gray-200">
          # <%= @room.title %>
        </span>
      </div>

      <!-- MESSAGES -->
      <div
        id="messages"
        phx-update="stream"
        class="flex-1 overflow-y-auto px-4 py-4 space-y-3 bg-gray-950"
      >
        <div :for={{id, message} <- @streams.messages}
             id={id}
             class="flex flex-col">

          <div class="flex items-baseline space-x-2">

            <!-- USERNAME (click opens card) -->
            <div class="relative">

              <span
                class="font-semibold text-indigo-400 cursor-pointer hover:bg-gray-800 px-1 py-0.5 rounded"
                phx-click="toggle_user"
                phx-value-id={message.user.id}
              >
                <%= message.user.username || "unknown" %>
              </span>

              <!-- CLICK CARD -->
              <%= if @open_user == message.user.id do %>
                <div
                  class="
                    absolute left-0 top-7 z-50
                    w-64 rounded-xl border border-gray-700
                    bg-gray-900 shadow-2xl p-4
                  "
                >
                  <div class="flex items-center space-x-3">

                    <div class="w-12 h-12 rounded-full bg-indigo-500 flex items-center justify-center font-bold">
                      <%= String.first(message.user.username || "?") %>
                    </div>

                    <div>
                      <div class="font-semibold text-white">
                        <%= message.user.username %>
                      </div>

                      <div class="text-sm text-gray-400">
                        Joined <%= Calendar.strftime(message.user.inserted_at, "%b %d, %Y") %>
                      </div>
                    </div>

                  </div>

                  <div class="mt-3 text-sm text-gray-300">
                    <!-- bio/status later -->
                  </div>
                </div>
              <% end %>

            </div>
          </div>

          <div class="text-gray-200 pl-0.5">
            <%= message.content %>
          </div>
        </div>
      </div>

      <!-- INPUT -->
      <form phx-submit="send"
            class="p-3 border-t border-gray-800 bg-gray-950 flex items-center space-x-2">

        <input
          type="text"
          name="msg"
          autocomplete="off"
          placeholder={"Send a message to ##{@room.title}..."}
          class="flex-1 bg-gray-800 text-white px-4 py-2 rounded-md outline-none focus:ring-2 focus:ring-indigo-500"
        />

        <button class="bg-indigo-600 hover:bg-indigo-500 px-4 py-2 rounded-md font-medium">
          Send
        </button>
      </form>

    </section>

    <!-- RIGHT SIDEBAR (Users) -->
    <aside class="w-64 border-l border-gray-800 flex flex-col bg-gray-950">
      <div class="px-4 py-3 font-bold text-gray-200 border-b border-gray-800">
        Users
      </div>

      <div class="flex-1 overflow-y-auto">
        <ul class="p-3 space-y-1">

          <li :for={user <- @users}
              class="relative">

            <!-- ROW -->
            <div
              class="flex items-center px-3 py-2 rounded-md text-gray-300 hover:bg-gray-800 transition cursor-pointer"
              phx-click="toggle_user"
              phx-value-id={user.id}
            >
              <span class="inline-block w-2 h-2 bg-green-500 rounded-full mr-2"></span>
              <%= user.username %>
            </div>

          </li>

        </ul>
      </div>
    </aside>

  </div>
  <%= if @open_user do %>
  <div class="fixed inset-0 z-50 flex items-center justify-center">

    <!-- backdrop -->
    <div
      class="absolute inset-0 bg-black/60"
      phx-click="close_user"
    ></div>

    <!-- modal -->
    <div class="relative w-96 rounded-xl border border-gray-700 bg-gray-900 shadow-2xl p-6">

      <% user = Enum.find(@users, &(&1.id == @open_user)) %>

      <div class="flex items-center space-x-3">
        <div class="w-12 h-12 rounded-full bg-indigo-500 flex items-center justify-center font-bold">
          <%= String.first(user.username || "?") %>
        </div>

        <div>
          <div class="font-semibold text-white">
            <%= user.username %>
          </div>

          <div class="text-sm text-gray-400">
            Joined <%= Calendar.strftime(user.inserted_at, "%b %d, %Y") %>
          </div>
        </div>
      </div>

      <div class="mt-4 text-sm text-gray-300">
        <!-- bio later -->
      </div>

    </div>
  </div>
  <% end %>
  """
end

@impl true
def mount(%{"id" => room_id}, _session, socket) do
    scope = socket.assigns.current_scope
    room = Discuss.ChatSpace.get_room!(scope, room_id)
    if connected?(socket) do
      DiscussWeb.Chat.ChatPubSub.subscribe(room.id)

      user = scope.user

      DiscussWeb.Presence.track(self(), "#{room.title}", user.id, %{
        joined_at: DateTime.utc_now()
      })
    end

    presences = DiscussWeb.Presence.list("#{room.title}")
    messages = Discuss.Chat.list_messages(scope, room.id)
    rooms = Discuss.ChatSpace.list_rooms(scope)

    user_ids =
      presences
      |> Map.keys()
      |> Enum.map(&String.to_integer/1)

    users = Discuss.Accounts.list_users_by_id(user_ids)

    socket =
      socket
      |> assign(:room, room)
      |> assign(:rooms, rooms)
      |> assign(:messages, [])
      |> assign(:input, "")
      |> assign(:users, users)
      |> assign(:open_user, nil)

    {:ok, socket
      |> stream(:messages, messages)}
  end

@impl true
  def handle_event("send", %{"msg" => msg}, socket) do
  scope = socket.assigns.current_scope
  room = socket.assigns.room
  temp = %{
    id: System.unique_integer([:positive]),
    content: msg,
    user: scope.user,
    room_id: room
  }

  socket =
    stream_insert(socket, :messages, temp)

  Task.start(fn ->
    Discuss.Chat.create_message(scope, room.id, %{"content" => msg})
  end)

  {:noreply, socket}
end

@impl true
def handle_info({:new_msg, user, msg}, socket) do
  message = %{
    id: System.unique_integer([:positive]),
    user: user,
    content: msg
  }

  {:noreply,
   stream_insert(socket, :messages, message)}
end

  def handle_info(%{event: "presence_diff"}, socket) do
    room = socket.assigns.room
    presences = DiscussWeb.Presence.list("#{room.title}")

    user_ids =
      presences
      |> Map.keys()
      |> Enum.map(&String.to_integer/1)

    users = Discuss.Accounts.list_users_by_id(user_ids)

    {:noreply, assign(socket, :users, users)}
  end

  @impl true
  def handle_event("toggle_user", %{"id" => id}, socket) do
    id = String.to_integer(id)

    open =
      if socket.assigns.open_user == id do
        nil
      else
        id
      end

    {:noreply, assign(socket, :open_user, open)}
  end

  @impl true
  def handle_event("close_user", _, socket) do
  {:noreply, assign(socket, :open_user, nil)}
  end
end
