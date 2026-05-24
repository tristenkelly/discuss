defmodule Discuss.ChatSpace.Room do
  use Ecto.Schema
  import Ecto.Changeset

  schema "rooms" do
    field :title, :string
    field :slug, :string
    belongs_to :user, Discuss.Accounts.User

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(room, attrs, user_scope) do
    room
    |> cast(attrs, [:title, :slug])
    |> validate_required([:title, :slug])
    |> put_change(:user, user_scope.user)
  end
end
