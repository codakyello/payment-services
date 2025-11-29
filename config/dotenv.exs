for path <- [".env", ".env.local"], File.exists?(path) do
  path
  |> File.read!()
  |> String.split("\n", trim: true)
  |> Enum.each(fn line ->
    cond do
      line == "" -> :ok
      String.starts_with?(line, "#") -> :ok
      true ->
        case String.split(line, "=", parts: 2) do
          [key, val] -> System.put_env(key, val)
          _ -> :ok
        end
    end
  end)
end
