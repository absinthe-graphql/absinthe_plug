defmodule Absinthe.Plug.ContentNegotiation do
  @moduledoc false

  # Accept-header content negotiation for the GraphQL over HTTP specification.
  #
  # https://http-spec.graphql.org/
  #
  # Media types are resolved following IETF RFC 9110 content negotiation, as
  # required by the specification (§5.1): the highest-priority supported media
  # type wins, where priority is the entry's `q` (quality) weight. A missing `q`
  # defaults to `1.0`, ties are broken by the order entries are listed, and an
  # entry with `q=0` is not acceptable.
  #
  # A missing or empty Accept header is treated as `*/*`, which resolves to the
  # legacy `application/json` media type to maximise compatibility with existing
  # clients.

  @graphql_response_json "application/graphql-response+json"
  @json "application/json"

  @type media_type :: :graphql_response_json | :json
  @type result :: {:ok, media_type} | :not_acceptable

  # Determine the response media type for a request's `Accept` header value(s).
  #
  # Accepts the list returned by `Plug.Conn.get_req_header(conn, "accept")`, a raw
  # header string, or `nil`. Returns `{:ok, :graphql_response_json}`,
  # `{:ok, :json}`, or `:not_acceptable`.
  @spec negotiate([String.t()] | String.t() | nil) :: result
  def negotiate(nil), do: negotiate("*/*")
  def negotiate([]), do: negotiate("*/*")
  def negotiate(accept) when is_list(accept), do: negotiate(Enum.join(accept, ","))
  def negotiate(""), do: negotiate("*/*")

  def negotiate(accept) when is_binary(accept) do
    accept
    |> String.replace(~r/\s/, "")
    |> String.downcase()
    |> String.split(",", trim: true)
    |> Enum.map(&{&1, quality(&1)})
    |> Enum.reject(fn {_entry, q} -> q <= 0.0 end)
    |> Enum.sort_by(fn {_entry, q} -> q end, :desc)
    |> Enum.find_value(:not_acceptable, fn {entry, _q} -> match_media_type(entry) end)
  end

  # The bare media type string for a negotiated media type. The charset is
  # intentionally omitted; `Plug.Conn.put_resp_content_type/3` appends
  # `; charset=utf-8`.
  @spec media_type_string(media_type) :: String.t()
  def media_type_string(:graphql_response_json), do: @graphql_response_json
  def media_type_string(:json), do: @json

  # The value for the `accept` response header on a `406 Not Acceptable`
  # response, listing the media types this server can produce.
  @spec supported_media_types() :: String.t()
  def supported_media_types do
    "#{@graphql_response_json}; charset=utf-8, #{@json}; charset=utf-8"
  end

  # The `q` (quality) weight for an Accept entry, per IETF RFC 9110. Defaults to
  # `1.0` when the parameter is absent or unparseable.
  @spec quality(String.t()) :: float
  defp quality(entry) do
    entry
    |> String.split(";")
    |> Enum.find_value(1.0, fn
      "q=" <> value -> parse_quality(value)
      _ -> nil
    end)
  end

  @spec parse_quality(String.t()) :: float
  defp parse_quality(value) do
    case Float.parse(value) do
      {q, ""} -> q
      _ -> 1.0
    end
  end

  @spec match_media_type(String.t()) :: {:ok, media_type} | nil
  defp match_media_type(entry) do
    [media_type | params] = String.split(entry, ";")
    charset = Enum.find(params, "charset=utf-8", &String.starts_with?(&1, "charset="))

    cond do
      media_type == @graphql_response_json and charset == "charset=utf-8" ->
        {:ok, :graphql_response_json}

      media_type in [@json, "application/*", "*/*"] and
          charset in ["charset=utf-8", "charset=utf8"] ->
        {:ok, :json}

      true ->
        nil
    end
  end
end
