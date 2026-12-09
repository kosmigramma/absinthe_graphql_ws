defmodule Absinthe.GraphqlWS.TransportTest do
  use ExUnit.Case, async: true

  alias Absinthe.GraphqlWS.{Socket, Transport}

  # socket.subscriptions maps each subscription's topic to its id. A complete
  # used to delete by id, which is not a key, so nothing was ever removed:
  # the map grew with every subscription the socket had made.
  test "a complete removes its subscription from the socket" do
    socket = %Socket{
      absinthe: %{},
      connect_info: %{},
      endpoint: Test.Site.Endpoint,
      handler: Test.Site.GraphSocket,
      keepalive: 30_000,
      pubsub: Test.Site.EndpointPubSub,
      subscriptions: %{
        "__absinthe__:doc:1:one" => "sub-1",
        "__absinthe__:doc:2:two" => "sub-2"
      }
    }

    assert {:ok, socket} =
             Transport.handle_inbound(%{"id" => "sub-1", "type" => "complete"}, socket)

    assert socket.subscriptions == %{"__absinthe__:doc:2:two" => "sub-2"}
  end
end
