# ember-promise-helpers

Template helpers for working with promises in Ember templates.

## Compatibility

- Ember.js v5.8 or above
- Embroider or ember-auto-import v2

## Installation

```sh
ember install ember-promise-helpers
```

## Usage

```hbs
{{#if (await this.model.author)}}
	{{get (await this.model.author) "name"}}
{{else}}
	No author!
{{/if}}
```

Helpers in this addon:

- `await`
- `is-pending`
- `is-rejected`
- `is-fulfilled`
- `promise-rejected-reason`
- `promise-all`
- `promise-hash`

## JavaScript/TypeScript Imports

For strict-mode templates (`.gts` / `.gjs`) or JS/TS usage, import from the package root:

```ts
import {
	awaitHelper,
	isFulfilled,
	isPending,
	isRejected,
	promiseAll,
	promiseHash,
	promiseRejectedReason,
} from 'ember-promise-helpers';
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT
