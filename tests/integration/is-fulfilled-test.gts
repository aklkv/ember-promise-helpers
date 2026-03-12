import { later } from '@ember/runloop';
import { tracked } from '@glimmer/tracking';
import createDeferred from '../helpers/deferred.ts';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import afterRender from '../helpers/after-render.ts';
import { isFulfilled } from '#src/index.ts';

module('integration - is-fulfilled helper', function (hooks) {
  setupRenderingTest(hooks);

  test('evaluates to false until the promise is resolved', async function (assert) {
    const deferred = createDeferred();
    const promise = deferred.promise;

    await render(
      <template>
        {{#if (isFulfilled promise)}}
          {{isFulfilled promise}}
        {{else}}
          idk if it's fulfilled
        {{/if}}
      </template>,
    );

    assert.dom().hasText(`idk if it's fulfilled`, 'evaluates to false');

    deferred.resolve('yay!');

    return afterRender(deferred.promise).then(() => {
      assert.dom().hasText('true', 'value changes and template re-renders');
    });
  });

  test('renders true when given already fulfilled promise', async function (assert) {
    const deferred = createDeferred();

    deferred.resolve('omg!');
    const promise = deferred.promise;

    await render(
      <template>
        {{#if (isFulfilled promise)}}
          {{isFulfilled promise}}
        {{else}}
          idk if it's fulfilled
        {{/if}}
      </template>,
    );

    return afterRender(deferred.promise).then(() => {
      assert.dom().hasText('true');
    });
  });

  test('evaluates to falsy given already rejected promise', function (assert) {
    const promise = new Promise((_, reject) => {
      // eslint-disable-next-line ember/no-runloop
      later(() => {
        reject(new Error('nooooo :('));
      }, 100);
    });

    return promise
      .catch(() => {})
      .then(async () => {
        await render(
          <template>
            {{#if (isFulfilled promise)}}
              {{isFulfilled promise}}
            {{else}}
              totally rejected
            {{/if}}
          </template>,
        );
        return afterRender(promise);
      })
      .then(() => {
        assert.dom().hasText('totally rejected');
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
        {{if (isFulfilled state.promise) "fulfilled" "rejected"}}
      </template>,
    );

    deferred1.resolve('number 1');

    // eslint-disable-next-line ember/no-runloop
    later(deferred2, 'resolve', 'number 2', 200);
    // eslint-disable-next-line ember/no-runloop
    later(deferred3, 'reject', new Error('nope'), 300);

    state.promise = deferred2.promise;
    state.promise = deferred3.promise;

    const allPromises = [deferred1, deferred2, deferred3].map((d) => d.promise);

    return afterRender(Promise.all(allPromises)).finally(() => {
      assert
        .dom()
        .hasText(
          'rejected',
          'the last set promise is rendered last even when other promises resolve first',
        );
    });
  });
});
