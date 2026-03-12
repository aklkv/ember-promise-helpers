import { later } from '@ember/runloop';
import { tracked } from '@glimmer/tracking';
import createDeferred from '../helpers/deferred.ts';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import afterRender from '../helpers/after-render.ts';
import { isPending } from '#src/index.ts';

module('integration - is-pending helper', function (hooks) {
  setupRenderingTest(hooks);

  test('is true until the promise resolves', async function (assert) {
    const deferred = createDeferred();
    const promise = deferred.promise;

    await render(
      <template>
        {{#if (isPending promise)}}
          Pending!
        {{else}}
          Done!
        {{/if}}
      </template>,
    );

    assert.dom().hasText('Pending!', 'is-pending is true before resolved');

    deferred.resolve('resolved!');

    return afterRender(deferred.promise).then(() => {
      assert.dom().hasText('Done!', 'is-pending is false after resolved');
    });
  });

  test('is true until the promise rejects', async function (assert) {
    const deferred = createDeferred();
    const promise = deferred.promise;

    await render(
      <template>
        {{#if (isPending promise)}}
          Pending!
        {{else}}
          Done!
        {{/if}}
      </template>,
    );

    assert.dom().hasText('Pending!', 'is-pending is false before resolved');

    void deferred.promise.catch(() => undefined);
    deferred.reject(new Error('oh noes'));

    return afterRender(deferred.promise).then(() => {
      assert.dom().hasText('Done!', 'is-pending is true after resolved');
    });
  });

  test('always renders with the last promise set', async function (assert) {
    const deferred1 = createDeferred();
    const deferred2 = createDeferred();
    const deferred3 = createDeferred();
    class State {
      @tracked promise: unknown;

      constructor(promise: unknown) {
        this.promise = promise;
      }
    }

    const state = new State(deferred1.promise);

    await render(
      <template>
        {{if (isPending state.promise) "pending" "not-pending"}}
      </template>,
    );

    deferred1.resolve('number 1');

    // eslint-disable-next-line ember/no-runloop
    later(deferred2, 'resolve', 'number 2', 200);

    state.promise = deferred2.promise;
    state.promise = deferred3.promise;

    const promises = [deferred1, deferred2].map((d) => d.promise);

    return afterRender(Promise.all(promises)).then(() => {
      assert
        .dom()
        .hasText(
          'pending',
          'the last set promise is rendered last even when other promises resolve first',
        );
    });
  });
});
