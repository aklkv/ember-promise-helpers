import PromiseProxyMixin from '@ember/object/promise-proxy-mixin';
import ObjectProxy from '@ember/object/proxy';
import { later } from '@ember/runloop';
import { tracked } from '@glimmer/tracking';
import createDeferred from '../helpers/deferred.ts';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, findAll, rerender } from '@ember/test-helpers';
import afterRender from '../helpers/after-render.ts';
import { awaitHelper } from '#src/index.ts';

function display(value: unknown): string {
  return typeof value === 'string' || typeof value === 'number'
    ? `${value}`
    : '';
}

module('integration - await helper', function (hooks) {
  setupRenderingTest(hooks);

  test('renders null until the promise is resolved', async function (assert) {
    const deferred = createDeferred<string>();
    const promise = deferred.promise;

    await render(
      <template>
        <span id="promise">{{awaitHelper promise}}</span>
      </template>,
    );

    assert.dom('#promise').exists({ count: 1 });
    assert.dom('#promise').hasText('');

    const text = 'yass!';

    deferred.resolve(text);

    return afterRender(deferred.promise).then(() => {
      assert
        .dom('#promise')
        .hasText(text, 're-renders when the promise is resolved');
    });
  });

  test('renders null until the promise is rejected', async function (assert) {
    const deferred = createDeferred<string>();
    const promise = deferred.promise;

    await render(
      <template>
        <span id="promise">{{awaitHelper promise}}</span>
      </template>,
    );

    assert.dom('#promise').hasText('');

    deferred.reject(new Error('oops'));

    return afterRender(deferred.promise).then(() => {
      assert
        .dom('#promise')
        .hasText('', 'value of re-render does not reveal reason for rejection');
    });
  });

  test('changing the promise changes the eventually rendered value', async function (assert) {
    const deferred1 = createDeferred<string>();
    const deferred2 = createDeferred<string>();
    class State {
      @tracked promise: Promise<string>;

      constructor(promise: Promise<string>) {
        this.promise = promise;
      }
    }

    const state = new State(deferred1.promise);

    await render(
      <template>
        <span id="promise">{{display (awaitHelper state.promise)}}</span>
      </template>,
    );

    const deferred1Text = 'hi';
    const deferred2Text = 'bye';

    deferred1.resolve(deferred1Text);

    return afterRender(deferred1.promise)
      .then(async () => {
        deferred2.resolve(deferred2Text);
        state.promise = deferred2.promise;
        return afterRender(deferred2.promise);
      })
      .then(() => {
        assert
          .dom('#promise')
          .hasText(deferred2Text, 'value updates when the promise changes');
      });
  });

  test('works with {{#each}} when promise resolves', async function (assert) {
    assert.expect(3);
    const deferred = createDeferred<Array<{ name: string }>>();
    const promise = deferred.promise;

    await render(
      <template>
        <ul>
          {{#each (awaitHelper promise) as |thing|}}
            <li>{{thing.name}}</li>
          {{else}}
            Nothing.
          {{/each}}
        </ul>
      </template>,
    );

    assert
      .dom()
      .hasText('Nothing.', '{{#each}} renders as empty until promise resolves');

    deferred.resolve([{ name: 'Katie' }, { name: 'Jenny' }, { name: 'Anna' }]);

    return afterRender(deferred.promise).then(() => {
      assert.dom('li').exists({ count: 3 });

      const names = findAll('li')
        .map((el) => el.textContent?.trim() ?? '')
        .join(' ');

      assert.equal(names, 'Katie Jenny Anna');
    });
  });

  test('works with {{#each}} when promise rejects', async function (assert) {
    const deferred = createDeferred<Array<{ name: string }>>();
    const promise = deferred.promise;

    await render(
      <template>
        <ul>
          {{#each (awaitHelper promise) as |thing|}}
            <li>{{thing.name}}</li>
          {{else}}
            Nothing.
          {{/each}}
        </ul>
      </template>,
    );

    assert
      .dom()
      .hasText('Nothing.', '{{#each}} renders as empty until promise rejects');

    deferred.reject(new Error('oh no'));

    return afterRender(deferred.promise).then(() => {
      assert.dom('li').doesNotExist();
    });
  });

  test('works with inline if when promise rejects', async function (assert) {
    const deferred = createDeferred();
    const promise = deferred.promise;

    await render(
      <template>
        <div
          class="foo {{if (awaitHelper promise) 'fullfilled' 'rejected'}}"
        ></div>
      </template>,
    );

    assert.dom('.foo').hasNoClass('fulfilled');

    deferred.reject(new Error('oh no'));

    return deferred.promise.catch(() => {
      assert.dom('.foo').hasNoClass('fulfilled');
    });
  });

  test('works with inline if when promise resolves', async function (assert) {
    const deferred = createDeferred();
    const promise = deferred.promise;

    await render(
      <template>
        <div
          id="foo"
          class="{{if (awaitHelper promise) 'fulfilled' 'rejected'}}"
        ></div>
      </template>,
    );

    assert.dom('#foo').hasNoClass('fulfilled');

    deferred.resolve('yay!');

    return afterRender(deferred.promise).then(() => {
      assert
        .dom('#foo')
        .hasClass('fulfilled', 'inline if updates with when promise resolves');
      deferred.resolve(undefined);
    });
  });

  test('always renders with the last promise set', async function (assert) {
    const deferred1 = createDeferred<string>();
    const deferred2 = createDeferred<string>();
    const deferred3 = createDeferred<string>();
    class State {
      @tracked promise: Promise<string>;

      constructor(promise: Promise<string>) {
        this.promise = promise;
      }
    }

    const state = new State(deferred3.promise);

    await render(<template>{{awaitHelper state.promise}}</template>);

    deferred1.resolve('number 1');

    // eslint-disable-next-line ember/no-runloop
    later(deferred2, 'resolve', 'number 2', 200);
    // eslint-disable-next-line ember/no-runloop
    later(deferred3, 'resolve', 'number 3', 500);

    state.promise = deferred2.promise;
    state.promise = deferred3.promise;

    return afterRender(
      Promise.all([deferred2.promise, deferred3.promise]),
    ).then(() => {
      assert
        .dom()
        .hasText(
          'number 3',
          'the last set promise is rendered last even when other promises resolve first',
        );
    });
  });

  test('passes through non-promise values unchanged', async function (assert) {
    const value = 42;

    await render(
      <template>
        <span id="promise">{{awaitHelper value}}</span>
      </template>,
    );

    assert.dom('#promise').exists({ count: 1 });
    assert.dom('#promise').hasText('42');
  });

  test('switching from promise to non-promise correctly ignores promise resolution', async function (assert) {
    const deferred = createDeferred<string>();
    class State {
      @tracked promise: Promise<string> | string;

      constructor(promise: Promise<string> | string) {
        this.promise = promise;
      }
    }

    const state = new State(deferred.promise);

    await render(
      <template>
        <span id="promise">{{display (awaitHelper state.promise)}}</span>
      </template>,
    );

    state.promise = 'iAmConstant';
    await rerender();
    assert.dom('#promise').hasText('iAmConstant');
    deferred.resolve('promiseFinished');

    return afterRender(deferred.promise).then(() => {
      assert
        .dom('#promise')
        .hasText('iAmConstant', 'ignores a promise that has been replaced');
    });
  });

  test('promises that get wrapped by RSVP.Promise.resolve still work correctly', async function (assert) {
    const deferred = createDeferred<{ foo: string }>();
    const ObjectPromiseProxy = ObjectProxy.extend(PromiseProxyMixin);
    const proxy = ObjectPromiseProxy.create() as ObjectProxy & {
      promise: Promise<{ foo: string }>;
    };
    proxy.promise = deferred.promise;
    const promise = proxy as unknown as PromiseLike<{ foo: string }>;

    await render(
      <template>
        {{#let (awaitHelper promise) as |obj|}}
          <span id="promise">{{obj.foo}}</span>
        {{/let}}
      </template>,
    );
    deferred.resolve({ foo: 'hasAValue' });

    return afterRender(deferred.promise).then(() => {
      assert.dom('#promise').hasText('hasAValue');
    });
  });
});
