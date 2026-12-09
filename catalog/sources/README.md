# Item sources

## Agency Agents

The catalog carries the Frontend Developer, Code Reviewer, Technical Writer,
and Software Architect from The Agency. The software delivery team includes
those four roles with the architect as lead. The reviewed configuration pins
the upstream commit and lists each role file by exact path. Each standalone
item records the original file's SHA-256. The team records the SHA-256 of the
sorted member file hashes and paths. [Pinned upstream tree](https://github.com/msitarzewski/agency-agents/tree/8ae6164602c95ca78828b148b9052460ee426885), [Reviewed configuration](agency-agents/tiers.json)

The importer retains the role prompts and profiles. The code review example
explains unsafe query construction and retains the parameterized-query fix.
Team members have a team introduction in their prompts. The developer,
reviewer, and architect can look up read-only context for a repository already
indexed by Ragentic. The writer works from supplied material. Install a role
on its own or use the team to install the four roles together in a workspace.

The full upstream MIT notice accompanies the items in their distributable
bundles. [MIT license and copyright notice](agency-agents/LICENSE)

## Ragentic examples

The diagram designer is an Agent that Blobly asks when a sentence on a diagram
is more than he can read word for word. It comes from the same pinned Ragentic
example source, carries no model (the installer picks one for the `large` tier)
and provides `agent-label:diagrams.ragentic.io/designer`, so an install offer
matches it by capability.

## Ragentic system health

The health team and four standalone agents come from the same pinned Ragentic
example. The importer clears example-specific model assignments so each
installation can use its own provider. Agents retain the example's read-only
tool lists and report evidence gaps as Unknown. [Reviewed configuration](ragentic-examples/items.json), [Ragentic license](../../LICENSE)

## Ragentic design system

`ragentic-design-system` is ragentic's look as one DesignSystem manifest
(`ragentic/portable/ragentic-design-system.yaml`): the tokens this site and
the console wear (`assets/css/app.css`), light and dark, the type scale,
radii and elevation. Its font, logos and icon are never in git: they are
files in the assets bucket under
`https://assets.ragentic.io/buckets/ragentic-assets/design/ragentic/`
(`inter.woff2`, Inter 5.1.1 under the SIL Open Font License, with
`inter-LICENSE.txt` beside it; `mark.svg`, `wordmark.svg`, `favicon.svg`,
`blobly.svg`). Changing one of them means uploading a new file under a new
name and changing the URL here, so an installed copy keeps the look it had
until it takes the new version.

## Model providers

These first-party templates use provider identifiers and endpoints from the
documentation. The item's license covers the template. Use of the provider is
subject to that provider's terms. [Ragentic license](../../LICENSE)

| Item | Setup after installation |
| --- | --- |
| `openai-direct` | Add an OpenAI API key as a Ragentic bearer credential and bind it to the provider's `spec.credential`. The template selects GPT-5 mini. [OpenAI model documentation](https://developers.openai.com/api/docs/models/gpt-5-mini) |
| `opencode-zen` | Add an OpenCode Console API key as a Ragentic bearer credential and bind it to the provider. The template uses the OpenCode Console pay-as-you-go Chat Completions endpoint with DeepSeek V4.1 Flash and DeepSeek V4 Pro. [Model endpoints](https://opencode.ai/docs/console/models/#endpoints), [Inference API](https://opencode.ai/docs/console/api/inference/#openai-chat-completions) |
| `opencode-relay` | Sign OpenCode in to a model provider on the relay machine, then run `ragentic model serve --opencode --name opencode-relay` with the Ragentic CLI profile for the installation. The CLI advertises the models available on that machine. Its tool calls use the relay operator's Ragentic profile. [Ragentic CLI relay guide](https://github.com/ragentic-io/ragentic/blob/main/docs/clients.md#agent-relays-ragentic-model-serve---claude-code---codex---gemini---opencode), [OpenCode CLI](https://opencode.ai/docs/cli/) |

To publish another OpenAI-compatible API, add a standalone `ModelProvider`
item with the documented public HTTPS base URL and compatible model IDs.
Supply the provider documentation for review. The build validates the
canonical URL and the allowed manifest fields offline. Keep API credentials,
headers and executable settings in the local installation.

Each Ragentic deployment approves its own provider destinations. The OpenAI
and OpenCode Console bases above are approved by default. A self-hosted
operator can add exact base URLs as a JSON array in
`RAGENTIC_REGISTRY_MODEL_PROVIDER_URLS`. For an additional endpoint,
Ragentic checks the local allowlist and pins the resolved public address
before sending requests.

## Refresh selected sources

Run the importers from the repository root. Both read bytes from the pinned
Git revision, including when reading from a local checkout.

```sh
mix catalog.import agency-agents
mix catalog.import ragentic-examples --from ../ragentic
mix catalog.build
mix catalog.validate
```

To review a different commit, pass its complete SHA with `--commit`. Check
the changed prompts, model tiers, tools, applicable rights and license notice.
Update the reviewed source pin and include the generated item files in the
same pull request.
