defmodule Manifests.Items.AgencyAgents do
  @moduledoc """
  agency-agents (https://github.com/msitarzewski/agency-agents) as items:
  one Agent item per selected role (`agency-<slug>`) and one Team item per
  selected division (`agency-team-<division>` with its lead and role Agents).

  The conversion is TeamSource's (`Manifests.Items.AgencyRoles`, a copy of
  ragentic's `Ragentic.Teams.Sources.Roles`). Upstream text supplies prompts,
  descriptions and profiles. The selected paths, tiers, tools, leads and
  categories come from the reviewed `catalog/sources/agency-agents/tiers.json`.
  """

  alias Manifests.CatalogTools.Catalog
  alias Manifests.Items.{AgencyRoles, Importer, RagenticSources}

  @max_archive 64 * 1024 * 1024
  @max_file 512 * 1024
  @prefix "agency-"

  def config_path(c), do: Catalog.path(c, "sources/agency-agents/tiers.json")

  def config(c) do
    path = config_path(c)
    notice = path |> Path.dirname() |> Path.join("LICENSE") |> File.read!()

    path
    |> Importer.read_json!()
    |> Map.put("licenseNotice", notice)
    |> Map.put("report", RagenticSources.report(c))
  end

  @doc """
  Import from a checkout (`:from`) or the pinned commit's archive. Options:
  `:from`, `:commit`. Answers `Importer.write_all/3`'s counts plus `:commit`.
  """
  def run(c, opts \\ []) do
    cfg = config(c)
    {files, commit} = files(cfg, opts)
    payloads = payloads(files, cfg, Importer.model_examples(c), commit)

    c
    |> Importer.write_all(payloads, &owned?(c, &1))
    |> Map.put(:commit, commit)
  end

  # an item this importer wrote: its id has the prefix and its origin is the
  # upstream library (Ragentic's own items may start with "agency-" too)
  defp owned?(c, id) do
    String.starts_with?(id, @prefix) and
      case File.read(Path.join(Manifests.Items.item_dir(c, id), "item.json")) do
        {:ok, body} -> get_in(JSON.decode!(body), ["item", "labels", "origin"]) == "agency-agents"
        _ -> true
      end
  end

  @doc """
  Items from role files (`[{path, bytes}]`), without versions. Pure; the
  importer test runs it on the shared fixture.
  """
  def payloads(files, %{"teams" => %{} = teams} = cfg, examples, commit) do
    curated(files, cfg, teams, examples, commit)
  end

  def payloads(files, cfg, examples, commit) do
    roles = roles(files, cfg)
    roles_by_path = Map.new(roles, &{&1.path, &1})
    sha = Map.new(files, fn {path, bytes} -> {path, Importer.sha256(bytes)} end)
    ws = get_in(cfg, ["params", "workspace", "default"]) || "agency"
    plan = plan(roles, cfg, ws)

    if plan.errors != [], do: raise("agency-agents: #{Enum.join(plan.errors, ", ")}")

    agents = Map.new(plan.agents, &{&1["metadata"]["name"], &1})

    models =
      Map.new(plan.agents, fn a ->
        name = a["metadata"]["name"]
        {name, Importer.model(tier_for(name, plan, cfg), examples)}
      end)

    agents = Map.new(agents, fn {name, a} -> {name, with_tools(a, models[name], cfg)} end)

    role_by_name =
      Map.new(
        plan.agents,
        &{&1["metadata"]["name"],
         get_in(&1, ["metadata", "annotations", "ragentic.io/source-path"])}
      )

    role_items =
      for {name, path} <- role_by_name, path != nil do
        role = Map.fetch!(roles_by_path, path)
        agent = put_in(agents[name], ["spec", "system"], role.body)
        role_label = get_in(cfg, ["roles", path, "role"])

        base(cfg)
        |> Map.merge(%{
          "id" => @prefix <> name,
          "item" =>
            item(cfg, "Agent", display(agent), description(agent), role.dir, ws)
            |> Map.put("keywords", keywords(agent, role.dir))
            |> put_in(["labels", "role"], role_label),
          "manifests" => [agent],
          "models" => %{name => models[name]},
          "provenance" => provenance(cfg, commit, path, sha[path])
        })
      end

    team_items =
      for team <- plan.teams do
        division = team["metadata"]["name"]
        lead = team["spec"]["lead"]
        members = [lead | team["spec"]["members"]] |> Enum.uniq()
        division_cfg = get_in(cfg, ["divisions", division]) || %{}
        paths = for m <- members, p = role_by_name[m], p != nil, do: p

        base(cfg)
        |> Map.merge(%{
          "id" => @prefix <> "team-" <> division,
          "item" =>
            item(
              cfg,
              "Team",
              division_cfg["title"] || "#{division} team",
              division_cfg["description"] ||
                "A curated Agency Agents team of #{length(paths)} roles, led by #{lead}.",
              division,
              ws
            )
            |> Map.put("keywords", [division, "team", "agency-agents"]),
          "manifests" => Enum.map(members, &agents[&1]) ++ [team],
          "models" => Map.new(members, &{&1, models[&1]}),
          "provenance" =>
            provenance(
              cfg,
              commit,
              division,
              paths
              |> Enum.sort()
              |> Enum.map_join("\n", &"#{sha[&1]}  #{&1}")
              |> Importer.sha256()
            )
        })
      end

    Enum.sort_by(role_items ++ team_items, & &1["id"])
  end

  # Every selected role as its own Agent item, and the curated teams of
  # `cfg["teams"]`: `slug => %{division, lead, members, title, description}`
  # with `lead` and `members` as role paths of one division. A team ships only
  # its own few roles, so installing it asks for a handful of models, not one
  # per role of the division.
  defp curated(files, cfg, teams, examples, commit) do
    roles = roles(files, cfg)
    sha = Map.new(files, fn {path, bytes} -> {path, Importer.sha256(bytes)} end)
    ws = get_in(cfg, ["params", "workspace", "default"]) || "agency"
    opts = [namespace: ws, source: "agency-agents", origin: "agency-agents"]

    # names come from one plan over every role, so they are unique across the catalog
    all = AgencyRoles.plan(roles, %{}, opts)
    name_of = Map.new(all.agents, &{source_path(&1), &1["metadata"]["name"]})
    role_of = Map.new(roles, &{&1.path, &1})

    role_items =
      for agent <- all.agents, path = source_path(agent), path != nil do
        role = Map.fetch!(role_of, path)
        name = agent["metadata"]["name"]
        model = Importer.model(need(cfg, role, false), examples)

        agent =
          agent
          |> put_in(["spec", "system"], role.body)
          |> put_tools(model, tools(cfg, role.dir))

        base(cfg)
        |> Map.merge(%{
          "id" => @prefix <> name,
          "item" =>
            item(cfg, "Agent", display(agent), description(agent), role.dir, ws)
            |> Map.put("keywords", keywords(agent, role.dir))
            |> put_in(["labels", "role"], get_in(cfg, ["roles", path, "role"])),
          "manifests" => [agent],
          "models" => %{name => model},
          "provenance" => provenance(cfg, commit, path, sha[path])
        })
      end

    team_items =
      for {slug, team} <- Enum.sort(teams) do
        paths = Enum.uniq([team["lead"] | team["members"]])
        members = for path <- paths, do: Map.fetch!(role_of, path)
        division = team["division"] || hd(members).dir
        lead = Map.fetch!(name_of, team["lead"])

        plan =
          AgencyRoles.plan(
            members,
            %{"teams" => %{"explicit" => %{slug => paths}}, "leads" => %{slug => lead}},
            opts
          )

        if plan.errors != [], do: raise("agency-agents: #{Enum.join(plan.errors, ", ")}")
        [doc] = plan.teams

        {agents, models} =
          plan.agents
          |> Enum.map(fn agent ->
            role = Map.fetch!(role_of, source_path(agent))
            name = agent["metadata"]["name"]
            model = Importer.model(need(cfg, role, name == lead), examples)
            {put_tools(agent, model, tools(cfg, role.dir)), {name, model}}
          end)
          |> Enum.unzip()

        ordered = Enum.sort_by(agents, &(&1["metadata"]["name"] != lead))

        base(cfg)
        |> Map.merge(%{
          "id" => @prefix <> "team-" <> slug,
          "item" =>
            item(cfg, "Team", team["title"], team["description"], division, ws)
            |> Map.put("keywords", Enum.uniq([division, "team", "agency-agents"])),
          "manifests" => ordered ++ [doc],
          "models" => Map.new(models),
          "provenance" =>
            provenance(
              cfg,
              commit,
              division,
              paths
              |> Enum.sort()
              |> Enum.map_join("\n", &"#{sha[&1]}  #{&1}")
              |> Importer.sha256()
            )
        })
      end

    (role_items ++ team_items)
    |> Enum.map(&RagenticSources.tried(&1, cfg["report"] || %{}))
    |> Enum.sort_by(& &1["id"])
  end

  defp source_path(agent),
    do: get_in(agent, ["metadata", "annotations", "ragentic.io/source-path"])

  # default < division < role; a team's lead also takes `lead`. A role calls
  # tools only where its division gives it some.
  defp need(cfg, role, lead?) do
    [
      cfg["default"],
      get_in(cfg, ["divisions", role.dir, "tier"]),
      Map.take(get_in(cfg, ["roles", role.path]) || %{}, ~w(tier why)),
      if(lead?, do: cfg["lead"]),
      get_in(cfg, ["overrides", role.slug])
    ]
    |> Enum.reject(&is_nil/1)
    |> Enum.reduce(%{}, &Map.merge(&2, &1))
    |> then(&if tools(cfg, role.dir) == [], do: Map.put(&1, "tools", false), else: &1)
  end

  defp tools(cfg, division) do
    case get_in(cfg, ["divisions", division, "tools"]) do
      list when is_list(list) -> list
      _ -> []
    end
  end

  defp put_tools(agent, %{"tools" => true}, [_ | _] = tools),
    do: put_in(agent, ["spec", "tools"], tools)

  defp put_tools(agent, _model, _tools), do: update_in(agent, ["spec"], &Map.delete(&1, "tools"))

  @doc "The Agent and Team documents of TeamSource's mapping (what the shared fixture pins)."
  def plan(roles, cfg, ws) do
    AgencyRoles.plan(roles, %{"leads" => cfg["leads"] || %{}},
      namespace: ws,
      source: "agency-agents",
      origin: "agency-agents"
    )
  end

  @doc "Parse exactly the selected role files and require each to be present."
  def roles(files, cfg) do
    by_path = Map.new(files)

    for {path, options} <- Enum.sort(Map.fetch!(cfg, "roles")) do
      with {:ok, bytes} when byte_size(bytes) <= @max_file <- Map.fetch(by_path, path),
           {:ok, role} <- AgencyRoles.parse(path, bytes) do
        adapt_role(role, options)
      else
        _ -> raise("agency-agents: selected role missing or unreadable: #{path}")
      end
    end
  end

  defp adapt_role(role, %{"replaceLines" => replacements}) do
    body =
      role.body
      |> String.split("\n")
      |> Enum.map_join("\n", fn line ->
        Enum.find_value(replacements, line, fn {prefix, replacement} ->
          if String.starts_with?(line, prefix), do: replacement
        end)
      end)

    %{role | body: body}
  end

  defp adapt_role(role, _options), do: role

  defp base(cfg) do
    %{
      "kind" => "item",
      "rights" => %{
        "license" => "MIT",
        "attribution" => "The Agency by msitarzewski and AgentLand Contributors",
        "notice" => cfg["licenseNotice"]
      }
    }
  end

  defp item(cfg, kind, title, description, division, ws) do
    categories = get_in(cfg, ["divisions", division, "categories"]) || ["ai"]

    %{
      "kind" => kind,
      "title" => String.slice(title, 0, 256),
      "description" => description |> plain() |> String.slice(0, 2000),
      "categories" => categories,
      "labels" => %{
        "kind" => String.downcase(kind),
        "origin" => "agency-agents",
        "domain" => get_in(cfg, ["divisions", division, "domain"]) || "software-engineering",
        "audience" => get_in(cfg, ["divisions", division, "audience"]) || "developer",
        "category" => hd(categories)
      },
      "publisher" => "agency-agents",
      "requires" => %{
        "ragentic" => cfg["requires"] || ">= 2026.11.0",
        "items" => [],
        "connectors" => []
      },
      "params" => %{
        "workspace" => %{"default" => ws, "description" => "the workspace the agents live in"}
      }
    }
  end

  # the catalog's listings use no em dashes: an aside set off by them becomes one set off by commas
  defp plain(text), do: Regex.replace(~r/\s*—\s*/u, text, ", ")

  defp display(agent),
    do: get_in(agent, ["spec", "profile", "displayName"]) || agent["metadata"]["name"]

  defp description(agent) do
    case get_in(agent, ["spec", "description"]) do
      d when is_binary(d) and d != "" -> d
      _ -> "#{display(agent)}, a role from agency-agents."
    end
  end

  defp keywords(agent, division) do
    words =
      agent
      |> display()
      |> String.downcase()
      |> String.split(~r/[^a-z0-9]+/, trim: true)
      |> Enum.filter(&(byte_size(&1) in 3..64))

    Enum.take(Enum.uniq([division | words] ++ ["agency-agents"]), 12)
  end

  defp provenance(cfg, commit, path, sha) do
    %{
      "repository" => cfg["upstream"]["repository"],
      "path" => path,
      "commit" => commit,
      "sha256" => sha
    }
  end

  # tiers.json: default < division < rules (in order, by slug glob) < overrides; leads get `lead`
  defp tier_for(name, plan, cfg) do
    lead? = Enum.any?(plan.teams, &(&1["spec"]["lead"] == name))

    division =
      Enum.find_value(plan.teams, fn t ->
        if name == t["spec"]["lead"] or name in t["spec"]["members"], do: t["metadata"]["name"]
      end)

    rules =
      for r <- cfg["rules"] || [], AgencyRoles.glob?(r["match"], name), do: Map.drop(r, ["match"])

    [cfg["default"], get_in(cfg, ["divisions", division, "tier"])]
    |> Kernel.++(rules)
    |> Kernel.++([if(lead?, do: cfg["lead"]), get_in(cfg, ["overrides", name])])
    |> Enum.reject(&is_nil/1)
    |> Enum.reduce(%{}, &Map.merge(&2, &1))
  end

  defp with_tools(agent, model, cfg) do
    if model["tools"],
      do: put_in(agent, ["spec", "tools"], Map.fetch!(cfg, "tools")),
      else: update_in(agent, ["spec"], &Map.delete(&1, "tools"))
  end

  ## Upstream files

  defp files(cfg, opts) do
    commit = Importer.pinned_commit!(opts[:commit] || cfg["upstream"]["commit"])
    paths = ["LICENSE" | Map.keys(cfg["roles"])]

    files =
      case opts[:from] do
        dir when is_binary(dir) ->
          for path <- paths, do: {path, Importer.git_file!(dir, commit, path)}

        nil ->
          download(cfg["upstream"]["repository"], commit, paths)
      end

    unless List.keyfind(files, "LICENSE", 0) == {"LICENSE", cfg["licenseNotice"]},
      do: raise("agency-agents: upstream LICENSE differs from the reviewed copy")

    {List.keydelete(files, "LICENSE", 0), commit}
  end

  defp download(repo, commit, paths) do
    %{status: 200, body: body} =
      Req.get!("https://codeload.github.com/#{repo}/tar.gz/#{commit}",
        decode_body: false,
        redirect: false
      )

    if byte_size(body) > @max_archive, do: raise("agency-agents: archive larger than 64 MB")
    {:ok, entries} = :erl_tar.extract({:binary, body}, [:compressed, :memory])

    for {name, bytes} <- entries,
        name = to_string(name),
        [_top | rest] = Path.split(name),
        rest != [],
        rel = Path.join(rest),
        rel in paths,
        byte_size(bytes) <= @max_file,
        do: {rel, bytes}
  end
end
