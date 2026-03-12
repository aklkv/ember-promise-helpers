import { later } from '@ember/runloop';
import { tracked } from '@glimmer/tracking';
import createDeferred from '../helpers/deferred.ts';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import afterRender from '../helpers/after-render.ts';
import { isRejected } from '#src/index.ts';

module('integration - is-rejected helper', function (hooks) {
  setupRenderingTest(hooks);

  test('evaluates to false until the promise is resolved', async function (assert) {
    const deferred = createDeferred();
    const promise = deferred.promise;

    await render(
      <template>
        {{#if (isRejected promise)}}
          {{isRejected promise}}
        {{else}}
          idk if it's rejected
        {{/if}}
      </template>,
    );

    assert.dom().hasText(`idk if it's rejected`, 'evaluates to false');

    deferred.reject(new Error('noooo :('));

    return afterRender(deferred.promise).then(() => {
      assert.dom().hasText('true', 'value changes and template re-renders');
    });
  });

  test('renders false when given already fulfilled promise', async function (assert) {
    const deferred = createDeferred();

    deferred.resolve('omg!');
    const promise = deferred.promise;

    await render(
      <template>
        {{#if (isRejected promise)}}
          {{isRejected promise}}
        {{else}}
          promise is already fulfilled
        {{/if}}
      </template>,
    );

    return afterRender(deferred.promise).then(() => {
      assert.dom().hasText('promise is already fulfilled');
    });
  });

  test('evaluates to true given an already rejected promise', function (assert) {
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
            {{#if (isRejected promise)}}
              {{isRejected promise}}
            {{else}}
              totally rejected
            {{/if}}
          </template>,
        );

        return afterRender(promise);
      })
      .then(() => {
        assert.dom().hasText('true');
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
        {{if (isRejected state.promise) "rejected" "not-rejected"}}
      </template>,
    );

    deferred1.resolve('number 1');

    // eslint-disable-next-line ember/no-runloop
    later(deferred2, 'resolve', 'number 2', 200);
    // eslint-disable-next-line ember/no-runloop
    later(deferred3, 'reject', new Error('hi'), 300);

    state.promise = deferred2.promise;
    state.promise = deferred3.promise;

    const promises = [deferred1, deferred2, deferred3].map((d) => d.promise);

    return afterRender(Promise.all(promises)).finally(() => {
      assert
        .dom()
        .hasText(
          'rejected',
          'the last set promise is rendered last even when other promises resolve first',
        );
    });
  });
});
