defmodule ResilientCart.Cart do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :string, autogenerate: false}
  schema "carts" do
    field :items, :map, default: %{}
    timestamps()
  end

  def changeset(cart, attrs) do
    cart
    |> cast(attrs, [:items])
    |> validate_required([:id])
  end
end
