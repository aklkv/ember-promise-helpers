import createDeferred from '../helpers/deferred.ts';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import afterRender from '../helpers/after-render.ts';
import {
  awaitHelper,
  isFulfilled,
  isPending,
  isRejected,
  promiseAll,
  promiseRejectedReason,
} from '#src/index.ts';

function display(value: unknown): string {
  return typeof value === 'string' ? value : '';
}

function join(values: [string, string] | null): string {
  return values ? values.join(',') : '';
}

module('integration - promise-all helper', function (hooks) {
  setupRenderingTest(hooks);

  test('works with iawait helper', async function (assert) {
    const deferred1 = createDeferred<string>();
    const deferred2 = createDeferred<string>();
    const promise1 = deferred1.promise;
    const promise2 = deferred2.promise;

    await render(
      <template>
        <span id="promise">{{join
            (awaitHelper (promiseAll promise1 promise2))
          }}</span>
      </template>,
    );

    assert.dom('#promise').exists({ count: 1 });
    assert.dom('#promise').hasText('');

    const text = 'yass!';

    deferred1.resolve(text);

    return afterRender(promise1)
      .then(() => {
        assert
          .dom('#promise')
          .hasText('', 're-renders when the first promise is resolved');
        deferred2.resolve(text);

        return afterRender(promise2);
      })
      .then(() => {
        assert
          .dom('#promise')
          .hasText(
            `${text},${text}`,
            're-renders when the second promise is resolved',
          );
      });
  });

  test('works with is-fulfilled helper', async function (assert) {
    const deferred1 = createDeferred<string>();
    const deferred2 = createDeferred<string>();
    const promise1 = deferred1.promise;
    const promise2 = deferred2.promise;

    await render(
      <template>
        {{#if (isFulfilled (promiseAll promise1 promise2))}}
          {{isFulfilled (promiseAll promise1 promise2)}}
        {{else}}
          idk if it's fulfilled
        {{/if}}
      </template>,
    );

    assert.dom().hasText(`idk if it's fulfilled`, 'evaluates to false');

    deferred1.resolve('yay!');

    return afterRender(promise1)
      .then(() => {
        assert.dom().hasText(`idk if it's fulfilled`, 'evaluates to false');
        deferred2.resolve('yay!');

        return afterRender(promise2);
      })
      .then(() => {
        assert.dom().hasText('true', 'value changes and template re-renders');
      });
  });

  test('works with is-pending helper', async function (assert) {
    const deferred1 = createDeferred<string>();
    const deferred2 = createDeferred<string>();
    const promise1 = deferred1.promise;
    const promise2 = deferred2.promise;

    await render(
      <template>
        {{#if (isPending (promiseAll promise1 promise2))}}
          Pending!
        {{else}}
          Done!
        {{/if}}
      </template>,
    );

    assert.dom().hasText('Pending!', 'is-pending is true before resolved');

    deferred1.resolve('resolved!');

    return afterRender(promise1)
      .then(() => {
        assert.dom().hasText('Pending!', 'is-pending is true before resolved');
        deferred2.resolve('resolved!');

        return afterRender(promise2);
      })
      .then(() => {
        assert.dom().hasText('Done!', 'is-pending is false after resolved');
      });
  });

  test('works with is-rejected helper', async function (assert) {
    const deferred1 = createDeferred<string>();
    const deferred2 = createDeferred<string>();
    const promise1 = deferred1.promise;
    const promise2 = deferred2.promise;

    await render(
      <template>
        {{#if (isRejected (promiseAll promise1 promise2))}}
          {{isRejected (promiseAll promise1 promise2)}}
        {{else}}
          idk if it's rejected
        {{/if}}
      </template>,
    );

    assert.dom().hasText(`idk if it's rejected`, 'evaluates to false');

    deferred1.reject('nope');

    return afterRender(Promise.all([promise1, promise2])).then(() => {
      assert.dom().hasText('true', 'value changes and template re-renders');
    });
  });

  test('works with promise-rejected-reason helper', async function (assert) {
    const deferred1 = createDeferred<string>();
    const deferred2 = createDeferred<string>();
    const promise1 = deferred1.promise;
    const promise2 = deferred2.promise;

    await render(
      <template>
        {{#if (promiseRejectedReason (promiseAll promise1 promise2))}}
          {{#let
            (promiseRejectedReason (promiseAll promise1 promise2))
            as |reason|
          }}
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

    deferred1.reject('nope');

    return afterRender(Promise.all([promise1, promise2])).then(() => {
      assert.dom().hasText('nope', 'false until rejection is known');
    });
  });
});
