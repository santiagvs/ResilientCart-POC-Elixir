defmodule ResilientCart.Repo.Migrations.CreateCarts do
  use Ecto.Migration

  def change do
    create table(:carts, primary_key: false) do
      add :id, :string, primary_key: true
      add :items, :map, default: "{}"
      timestamps()
    end
  end
end
