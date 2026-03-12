// Easily allow apps, which are not yet using strict mode templates, to consume your Glint types.
// See https://typed-ember.gitbook.io/glint/environments/ember/authoring-addons

import type AwaitHelper from './helpers/await.ts';
import type IsFulfilledHelper from './helpers/is-fulfilled.ts';
import type IsPendingHelper from './helpers/is-pending.ts';
import type IsRejectedHelper from './helpers/is-rejected.ts';
import type PromiseAllHelper from './helpers/promise-all.ts';
import type PromiseHashHelper from './helpers/promise-hash.ts';
import type PromiseRejectedReasonHelper from './helpers/promise-rejected-reason.ts';

export default interface Registry {
  await: typeof AwaitHelper;
  'is-fulfilled': typeof IsFulfilledHelper;
  'is-pending': typeof IsPendingHelper;
  'is-rejected': typeof IsRejectedHelper;
  'promise-all': typeof PromiseAllHelper;
  'promise-hash': typeof PromiseHashHelper;
  'promise-rejected-reason': typeof PromiseRejectedReasonHelper;
}
