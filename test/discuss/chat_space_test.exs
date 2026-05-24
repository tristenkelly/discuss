defmodule Discuss.ChatSpaceTest do
  use Discuss.DataCase

  alias Discuss.ChatSpace

  describe "rooms" do
    alias Discuss.ChatSpace.Room

    import Discuss.AccountsFixtures, only: [user_scope_fixture: 0]
    import Discuss.ChatSpaceFixtures

    @invalid_attrs %{title: nil, slug: nil}

    test "list_rooms/1 returns all scoped rooms" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      room = room_fixture(scope)
      other_room = room_fixture(other_scope)
      assert ChatSpace.list_rooms(scope) == [room]
      assert ChatSpace.list_rooms(other_scope) == [other_room]
    end

    test "get_room!/2 returns the room with given id" do
      scope = user_scope_fixture()
      room = room_fixture(scope)
      other_scope = user_scope_fixture()
      assert ChatSpace.get_room!(scope, room.id) == room
      assert_raise Ecto.NoResultsError, fn -> ChatSpace.get_room!(other_scope, room.id) end
    end

    test "create_room/2 with valid data creates a room" do
      valid_attrs = %{title: "some title", slug: "some slug"}
      scope = user_scope_fixture()

      assert {:ok, %Room{} = room} = ChatSpace.create_room(scope, valid_attrs)
      assert room.title == "some title"
      assert room.slug == "some slug"
      assert room.user_id == scope.user.id
    end

    test "create_room/2 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      assert {:error, %Ecto.Changeset{}} = ChatSpace.create_room(scope, @invalid_attrs)
    end

    test "update_room/3 with valid data updates the room" do
      scope = user_scope_fixture()
      room = room_fixture(scope)
      update_attrs = %{title: "some updated title", slug: "some updated slug"}

      assert {:ok, %Room{} = room} = ChatSpace.update_room(scope, room, update_attrs)
      assert room.title == "some updated title"
      assert room.slug == "some updated slug"
    end

    test "update_room/3 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      room = room_fixture(scope)

      assert_raise MatchError, fn ->
        ChatSpace.update_room(other_scope, room, %{})
      end
    end

    test "update_room/3 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      room = room_fixture(scope)
      assert {:error, %Ecto.Changeset{}} = ChatSpace.update_room(scope, room, @invalid_attrs)
      assert room == ChatSpace.get_room!(scope, room.id)
    end

    test "delete_room/2 deletes the room" do
      scope = user_scope_fixture()
      room = room_fixture(scope)
      assert {:ok, %Room{}} = ChatSpace.delete_room(scope, room)
      assert_raise Ecto.NoResultsError, fn -> ChatSpace.get_room!(scope, room.id) end
    end

    test "delete_room/2 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      room = room_fixture(scope)
      assert_raise MatchError, fn -> ChatSpace.delete_room(other_scope, room) end
    end

    test "change_room/2 returns a room changeset" do
      scope = user_scope_fixture()
      room = room_fixture(scope)
      assert %Ecto.Changeset{} = ChatSpace.change_room(scope, room)
    end
  end
end
