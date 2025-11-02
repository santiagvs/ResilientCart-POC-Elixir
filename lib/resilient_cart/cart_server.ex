defmodule ResilientCart.CartServer do
  use GenServer
  alias ResilientCart.Repo
  alias ResilientCart.Cart

  def start_link(cart_id) do
    GenServer.start_link(__MODULE__, cart_id, name: via_tuple(cart_id))
  end

  defp via_tuple(cart_id), do: {:via, Registry, {ResilientCart.Registry, cart_id}}

  @impl true
  def init(cart_id) do
    cart = Repo.get(Cart, cart_id) || create_cart(cart_id)
    {:ok, cart}
  end

  def create_cart(cart_id) do
    %Cart{id: cart_id, items: %{}}
    |> Repo.insert!()
  end

  def add_item(cart_id, product_id, quantity) do
    GenServer.call(via_tuple(cart_id), {:add_item, product_id, quantity})
  end

  def get_state(cart_id) do
    GenServer.call(via_tuple(cart_id), :get_state)
  end

  @impl true
  def handle_call({:add_item, product_id, quantity}, _from, cart) do
    new_items = Map.update(cart.items, product_id, quantity, &(&1 + quantity))

    changeset = Cart.changeset(cart, %{items: new_items})

    case Repo.update(changeset) do
      {:ok, saved_cart} ->
        :telemetry.execute([:cart, :item_added], %{duration: 1}, %{cart_id: cart.id})

        Phoenix.PubSub.broadcast(
          ResilientCart.PubSub,
          "cart:#{cart.id}",
          {:cart_updated, saved_cart}
        )

        {:reply, {:ok, saved_cart}, saved_cart}

      {:error, changeset} ->
        {:reply, {:error, changeset}, cart}
    end
  end

  @impl true
  def handle_call(:get_state, _from, cart) do
    {:reply, cart, cart}
  end

  @impl true
  def terminate(_reason, cart) do
    :telemetry.execute([:cart, :crashed], %{}, %{cart_id: cart.id})
  end
end
