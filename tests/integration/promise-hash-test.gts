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
  promiseHash,
  promiseRejectedReason,
} from '#src/index.ts';

function display(value: unknown): string {
  return typeof value === 'string' ? value : '';
}

module('integration - promise-hash helper', function (hooks) {
  setupRenderingTest(hooks);

  test('works with await helper', async function (assert) {
    const deferred1 = createDeferred<string>();
    const deferred2 = createDeferred<string>();
    const promise1 = deferred1.promise;
    const promise2 = deferred2.promise;

    await render(
      <template>
        {{#let
          (awaitHelper (promiseHash promise1=promise1 promise2=promise2))
          as |promiseAll|
        }}
          {{#if promiseAll}}
            <span id="promise1">{{promiseAll.promise1}}</span>
            <span id="promise2">{{promiseAll.promise2}}</span>
          {{/if}}
        {{/let}}
      </template>,
    );

    assert.dom('#promise1').doesNotExist();
    assert.dom('#promise2').doesNotExist();

    deferred1.resolve('promise1 resolved');

    return afterRender(promise1)
      .then(() => {
        assert.dom('#promise1').doesNotExist();
        assert.dom('#promise2').doesNotExist();
        deferred2.resolve('promise2 resolved');

        return afterRender(promise2);
      })
      .then(() => {
        assert
          .dom('#promise1')
          .hasText(
            'promise1 resolved',
            're-renders when the first promise is resolved',
          );
        assert
          .dom('#promise2')
          .hasText(
            'promise2 resolved',
            're-renders when the first promise is resolved',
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
        {{#let
          (promiseHash promise1=promise1 promise2=promise2)
          as |promiseAll|
        }}
          {{#if (isFulfilled promiseAll)}}
            {{isFulfilled promiseAll}}
          {{else}}
            idk if it's fulfilled
          {{/if}}
        {{/let}}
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
        {{#if (isPending (promiseHash promise1=promise1 promise2=promise2))}}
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
        {{#let
          (promiseHash promise1=promise1 promise2=promise2)
          as |promiseAll|
        }}
          {{#if (isRejected promiseAll)}}
            {{isRejected promiseAll}}
          {{else}}
            idk if it's rejected
          {{/if}}
        {{/let}}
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
        {{#let
          (promiseHash promise1=promise1 promise2=promise2)
          as |promiseAll|
        }}
          {{#if (promiseRejectedReason promiseAll)}}
            {{#let (promiseRejectedReason promiseAll) as |reason|}}
              {{display reason}}
            {{/let}}
          {{else}}
            Probably not rejected yet.
          {{/if}}
        {{/let}}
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
