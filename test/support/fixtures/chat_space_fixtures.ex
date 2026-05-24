defmodule Discuss.ChatSpaceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Discuss.ChatSpace` context.
  """

  @doc """
  Generate a room.
  """
  def room_fixture(scope, attrs \\ %{}) do
    attrs =
      Enum.into(attrs, %{
        slug: "some slug",
        title: "some title"
      })

    {:ok, room} = Discuss.ChatSpace.create_room(scope, attrs)
    room
  end
end
