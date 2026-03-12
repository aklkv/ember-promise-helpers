import createDeferred from '../helpers/deferred.ts';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import afterRender from '../helpers/after-render.ts';
import { promiseRejectedReason } from '#src/index.ts';

function display(value: unknown): string {
  return typeof value === 'string' ? value : '';
}

module('integration - promise-rejected-reason error', function (hooks) {
  setupRenderingTest(hooks);

  test('is false until the promise rejects', async function (assert) {
    const deferred = createDeferred();
    const promise = deferred.promise;

    await render(
      <template>
        {{#if (promiseRejectedReason promise)}}
          {{#let (promiseRejectedReason promise) as |reason|}}
            {{display reason}}
          {{/let}}
        {{else}}
          Probably not rejected yet.
        {{/if}}
      </template>,
    );

    assert
      .dom()
      .hasText('Probably not rejected yet.', 'false until rejection is known');

    deferred.reject('nope');

    return afterRender(deferred.promise).then(() => {
      assert.dom().hasText('nope', 'false until rejection is known');
    });
  });

  test('is false when the promise resolves', async function (assert) {
    const deferred = createDeferred();
    const promise = deferred.promise;

    await render(
      <template>
        {{#if (promiseRejectedReason promise)}}
          {{#let (promiseRejectedReason promise) as |reason|}}
            {{display reason}}
          {{/let}}
        {{else}}
          Probably not rejected yet.
        {{/if}}
      </template>,
    );

    assert
      .dom()
      .hasText('Probably not rejected yet.', 'false before promise resolves');

    deferred.resolve(true);

    return afterRender(deferred.promise).then(() => {
      assert
        .dom()
        .hasText('Probably not rejected yet.', 'false after promise resolves');
    });
  });
});
