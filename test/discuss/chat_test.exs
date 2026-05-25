defmodule Discuss.ChatTest do
  use Discuss.DataCase

  alias Discuss.Chat

  describe "messages" do
    alias Discuss.Chat.Message

    import Discuss.AccountsFixtures, only: [user_scope_fixture: 0]
    import Discuss.ChatFixtures
    import Discuss.ChatSpaceFixtures

    @invalid_attrs %{content: nil}

    test "list_messages/1 returns all scoped messages" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      room = room_fixture(scope)
      other_room = room_fixture(other_scope)
      message = message_fixture(scope, room.id)
      other_message = message_fixture(other_scope, other_room.id)
      assert Chat.list_messages(scope, room.id) == [message]
      assert Chat.list_messages(other_scope, other_room.id) == [other_message]
    end

    test "get_message!/2 returns the message with given id" do
      scope = user_scope_fixture()
      room = room_fixture(scope)
      message = message_fixture(scope, room.id)
      other_scope = user_scope_fixture()
      assert Chat.get_message!(scope, message.id, room.id) == message
      assert_raise Ecto.NoResultsError, fn -> Chat.get_message!(other_scope, message.id, room.id) end
    end

    test "create_message/2 with valid data creates a message" do
      valid_attrs = %{content: "some content"}
      scope = user_scope_fixture()
      room = room_fixture(scope)

      assert {:ok, %Message{} = message} = Chat.create_message(scope, room.id, valid_attrs)
      assert message.content == "some content"
      assert message.user_id == scope.user.id
    end

    test "create_message/2 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      room = room_fixture(scope)
      assert {:error, %Ecto.Changeset{}} = Chat.create_message(scope, room.id, @invalid_attrs)
    end

    test "update_message/3 with valid data updates the message" do
      scope = user_scope_fixture()
      room = room_fixture(scope)
      message = message_fixture(scope, room.id)
      update_attrs = %{content: "some updated content"}

      assert {:ok, %Message{} = message} = Chat.update_message(scope, message, update_attrs, room.id)
      assert message.content == "some updated content"
    end

    test "update_message/3 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      room = room_fixture(scope)
      message = message_fixture(scope, room.id)

      assert_raise MatchError, fn ->
        Chat.update_message(other_scope, message, %{}, room.id)
      end
    end

    test "update_message/3 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      room = room_fixture(scope)
      message = message_fixture(scope, room.id)
      assert {:error, %Ecto.Changeset{}} = Chat.update_message(scope, message, @invalid_attrs, room.id)
      assert message == Chat.get_message!(scope, message.id, room.id)
    end

    test "delete_message/2 deletes the message" do
      scope = user_scope_fixture()
      room = room_fixture(scope)
      message = message_fixture(scope, room.id)
      assert {:ok, %Message{}} = Chat.delete_message(scope, message)
      assert_raise Ecto.NoResultsError, fn -> Chat.get_message!(scope, message.id, room.id) end
    end

    test "delete_message/2 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      room = room_fixture(scope)
      message = message_fixture(scope, room.id)
      assert_raise MatchError, fn -> Chat.delete_message(other_scope, message) end
    end

    test "change_message/2 returns a message changeset" do
      scope = user_scope_fixture()
      room = room_fixture(scope)
      message = message_fixture(scope, room.id)
      assert %Ecto.Changeset{} = Chat.change_message(scope, message, room.id)
    end
  end
end
