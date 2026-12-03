defmodule Absinthe.Plug.GraphqlOverHttpTest do
  use Absinthe.Plug.TestCase
  alias Absinthe.Plug.TestSchema

  @graphql_response_json "application/graphql-response+json"
  @json "application/json"

  @valid_query "{ item(id: \"foo\") { name } }"
  # `nonexistent` is not a field on Item -> validation failure (not a parse failure).
  @validation_error_query "{ item(id: \"foo\") { nonexistent } }"
  # An unclosed selection set -> document parse failure.
  @parse_error_query "{"
  # The `user` field resolves to an error with no context user, yielding
  # `data: %{"user" => nil}` alongside an `errors` entry (partial success).
  @partial_query "{ user }"

  defp opts(extra \\ []) do
    Absinthe.Plug.init([schema: TestSchema, graphql_over_http: true] ++ extra)
  end

  defp post(query, accept) do
    conn(:post, "/", Jason.encode!(%{query: query}))
    |> put_req_header("content-type", @json)
    |> maybe_accept(accept)
    |> plug_parser()
    |> Absinthe.Plug.call(opts())
  end

  defp maybe_accept(conn, nil), do: conn
  defp maybe_accept(conn, accept), do: put_req_header(conn, "accept", accept)

  defp content_type(conn), do: conn |> get_resp_header("content-type") |> List.first()

  # Mirrors the `pass: ["*/*"]` config recommended in the docs, which lets an
  # unsupported Content-Type through to `Absinthe.Plug` rather than having
  # `Plug.Parsers` raise its own 415.
  defp lenient_parser(conn) do
    opts =
      Plug.Parsers.init(
        parsers: [:urlencoded, :multipart, :json, Absinthe.Plug.Parser],
        pass: ["*/*"],
        json_decoder: Jason
      )

    Plug.Parsers.call(conn, opts)
  end

  describe "Accept: application/graphql-response+json" do
    test "a successful query is 200 with the graphql-response+json content type" do
      conn = post(@valid_query, @graphql_response_json)
      assert conn.status == 200
      assert content_type(conn) == "#{@graphql_response_json}; charset=utf-8"
      assert Jason.decode!(conn.resp_body) == %{"data" => %{"item" => %{"name" => "Foo"}}}
    end

    test "a validation failure is 422" do
      conn = post(@validation_error_query, @graphql_response_json)
      assert conn.status == 422
      assert content_type(conn) == "#{@graphql_response_json}; charset=utf-8"
      assert %{"errors" => [_ | _]} = Jason.decode!(conn.resp_body)
      refute Map.has_key?(Jason.decode!(conn.resp_body), "data")
    end

    test "a document parse failure is 400" do
      conn = post(@parse_error_query, @graphql_response_json)
      assert conn.status == 400
      assert content_type(conn) == "#{@graphql_response_json}; charset=utf-8"
    end

    test "partial success (data and errors) is 294" do
      conn = post(@partial_query, @graphql_response_json)
      assert conn.status == 294
      body = Jason.decode!(conn.resp_body)
      assert body["data"] == %{"user" => nil}
      assert [_ | _] = body["errors"]
    end
  end

  describe "Accept: application/json (legacy client)" do
    test "a successful query is 200 with the application/json content type" do
      conn = post(@valid_query, @json)
      assert conn.status == 200
      assert content_type(conn) == "#{@json}; charset=utf-8"
    end

    test "partial success is 200, not 294" do
      conn = post(@partial_query, @json)
      assert conn.status == 200
      assert Jason.decode!(conn.resp_body)["data"] == %{"user" => nil}
    end

    test "a validation failure is 200, not 422" do
      conn = post(@validation_error_query, @json)
      assert conn.status == 200
    end

    test "a document parse failure is 200, not 400" do
      conn = post(@parse_error_query, @json)
      assert conn.status == 200
    end
  end

  describe "Accept negotiation edge cases" do
    test "a missing Accept header is treated as legacy application/json" do
      conn = post(@valid_query, nil)
      assert conn.status == 200
      assert content_type(conn) == "#{@json}; charset=utf-8"
    end

    test "an unacceptable Accept header is 406 with an accept response header" do
      conn = post(@valid_query, "text/html")
      assert conn.status == 406

      assert get_resp_header(conn, "accept") == [
               "#{@graphql_response_json}; charset=utf-8, #{@json}; charset=utf-8"
             ]
    end

    test "graphql-response+json is chosen when listed ahead of application/json" do
      conn = post(@valid_query, "#{@graphql_response_json}, #{@json};q=0.9")
      assert conn.status == 200
      assert content_type(conn) == "#{@graphql_response_json}; charset=utf-8"
    end
  end

  describe "request Content-Type" do
    test "an unsupported POST Content-Type is 415" do
      conn =
        conn(:post, "/", "some body")
        |> put_req_header("content-type", "text/plain")
        |> put_req_header("accept", @graphql_response_json)
        |> lenient_parser()
        |> Absinthe.Plug.call(opts())

      assert conn.status == 415
      assert content_type(conn) == "#{@graphql_response_json}; charset=utf-8"
    end

    test "application/graphql (a supported alternate type) is not rejected" do
      conn =
        conn(:post, "/", @valid_query)
        |> put_req_header("content-type", "application/graphql")
        |> put_req_header("accept", @graphql_response_json)
        |> plug_parser()
        |> Absinthe.Plug.call(opts())

      assert conn.status == 200
      assert Jason.decode!(conn.resp_body) == %{"data" => %{"item" => %{"name" => "Foo"}}}
    end
  end

  describe "HTTP method" do
    @mutation "mutation { addItem { name } }"

    test "a mutation over GET is 405 with an Allow header" do
      conn =
        conn(:get, "/", query: @mutation)
        |> put_req_header("content-type", "application/x-www-form-urlencoded")
        |> put_req_header("accept", @graphql_response_json)
        |> plug_parser()
        |> Absinthe.Plug.call(opts())

      assert conn.status == 405
      assert get_resp_header(conn, "allow") == ["GET, POST"]
      assert content_type(conn) == "#{@graphql_response_json}; charset=utf-8"
    end
  end

  describe "transport batching (outside the specification)" do
    test "a batched request stays 200 even with a per-operation validation error" do
      body =
        Jason.encode!([
          %{id: "1", query: @valid_query},
          %{id: "2", query: @validation_error_query}
        ])

      conn =
        conn(:post, "/", body)
        |> put_req_header("content-type", @json)
        |> put_req_header("accept", @graphql_response_json)
        |> plug_parser()
        |> Absinthe.Plug.call(opts())

      assert conn.status == 200
    end

    test "a batched request is 422 when batching is disabled" do
      body = Jason.encode!([%{query: @valid_query}, %{query: @valid_query}])

      conn =
        conn(:post, "/", body)
        |> put_req_header("content-type", @json)
        |> put_req_header("accept", @graphql_response_json)
        |> plug_parser()
        |> Absinthe.Plug.call(opts(batching: false))

      assert conn.status == 422
    end

    test "a batched request is 422 when it exceeds max_batch_size" do
      body = Jason.encode!([%{query: @valid_query}, %{query: @valid_query}])

      conn =
        conn(:post, "/", body)
        |> put_req_header("content-type", @json)
        |> put_req_header("accept", @graphql_response_json)
        |> plug_parser()
        |> Absinthe.Plug.call(opts(batching: true, max_batch_size: 1))

      assert conn.status == 422
    end
  end

  describe "with graphql_over_http disabled (legacy default)" do
    test "a validation failure is 200, not 422" do
      conn =
        conn(:post, "/", Jason.encode!(%{query: @validation_error_query}))
        |> put_req_header("content-type", @json)
        |> put_req_header("accept", @graphql_response_json)
        |> plug_parser()
        |> Absinthe.Plug.call(Absinthe.Plug.init(schema: TestSchema))

      assert conn.status == 200
    end
  end
end
