import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import { pageTitle } from 'ember-page-title';
import {
  awaitHelper,
  isFulfilled,
  isPending,
  isRejected,
  promiseAll,
  promiseHash,
  promiseRejectedReason,
} from '#src/index.ts';

interface Deferred<T> {
  promise: Promise<T>;
  resolve: (value: T | PromiseLike<T>) => void;
  reject: (reason?: unknown) => void;
}

function display(value: unknown, fallback = '-'): string {
  if (value === null || value === undefined || value === '') {
    return fallback;
  }

  if (
    typeof value === 'string' ||
    typeof value === 'number' ||
    typeof value === 'boolean' ||
    typeof value === 'bigint'
  ) {
    return `${value}`;
  }

  return fallback;
}

function createDeferred<T>(): Deferred<T> {
  let resolve!: (value: T | PromiseLike<T>) => void;
  let reject!: (reason?: unknown) => void;

  const promise = new Promise<T>((res, rej) => {
    resolve = res;
    reject = rej;
  });

  return { promise, resolve, reject };
}

class DemoState {
  @tracked leftPromise: Promise<string>;
  @tracked rightPromise: Promise<string>;
  @tracked racePromise: Promise<string>;

  #leftDeferred: Deferred<string>;
  #rightDeferred: Deferred<string>;
  #raceDeferred: Deferred<string>;

  constructor() {
    this.#leftDeferred = createDeferred<string>();
    this.#rightDeferred = createDeferred<string>();
    this.#raceDeferred = createDeferred<string>();
    this.leftPromise = this.#leftDeferred.promise;
    this.rightPromise = this.#rightDeferred.promise;
    this.racePromise = this.#raceDeferred.promise;
  }

  reset = () => {
    this.#leftDeferred = createDeferred<string>();
    this.#rightDeferred = createDeferred<string>();
    this.#raceDeferred = createDeferred<string>();
    this.leftPromise = this.#leftDeferred.promise;
    this.rightPromise = this.#rightDeferred.promise;
    this.racePromise = this.#raceDeferred.promise;
  };

  resolveLeft = () => {
    this.#leftDeferred.resolve('left resolved');
  };

  rejectLeft = () => {
    this.#leftDeferred.reject('left rejected');
  };

  resolveRight = () => {
    this.#rightDeferred.resolve('right resolved');
  };

  rejectRight = () => {
    this.#rightDeferred.reject('right rejected');
  };

  runRaceDemo = () => {
    const slow = createDeferred<string>();
    const fast = createDeferred<string>();

    this.racePromise = slow.promise;
    this.racePromise = fast.promise;

    fast.resolve('fast result wins');

    window.setTimeout(() => {
      slow.resolve('slow result should be ignored');
    }, 250);
  };
}

const demo = new DemoState();

<template>
  {{pageTitle "Promise Helpers Demo"}}

  <main>
    <h1>ember-promise-helpers demo</h1>
    <p>Use the buttons to resolve/reject two promises and observe helper
      behavior.</p>

    <p>
      <button type="button" {{on "click" demo.resolveLeft}}>Resolve Left</button>
      <button type="button" {{on "click" demo.rejectLeft}}>Reject Left</button>
      <button type="button" {{on "click" demo.resolveRight}}>Resolve Right</button>
      <button type="button" {{on "click" demo.rejectRight}}>Reject Right</button>
      <button type="button" {{on "click" demo.reset}}>Reset</button>
    </p>

    <h2>Single Promise Helpers</h2>
    <ul>
      <li>left pending: {{if (isPending demo.leftPromise) "yes" "no"}}</li>
      <li>left fulfilled: {{if (isFulfilled demo.leftPromise) "yes" "no"}}</li>
      <li>left rejected: {{if (isRejected demo.leftPromise) "yes" "no"}}</li>
      <li>
        left rejected reason known:
        {{if (promiseRejectedReason demo.leftPromise) "yes" "no"}}
      </li>
      <li>left settled value: {{awaitHelper demo.leftPromise}}</li>
      <li>
        left rejection reason:
        {{display (promiseRejectedReason demo.leftPromise)}}
      </li>
      <li>right settled value: {{awaitHelper demo.rightPromise}}</li>
      <li>
        right rejection reason:
        {{display (promiseRejectedReason demo.rightPromise)}}
      </li>
    </ul>

    <h2>promise-all Helper</h2>
    <ul>
      <li>
        all pending:
        {{if
          (isPending (promiseAll demo.leftPromise demo.rightPromise))
          "yes"
          "no"
        }}
      </li>
      <li>
        all fulfilled:
        {{if
          (isFulfilled (promiseAll demo.leftPromise demo.rightPromise))
          "yes"
          "no"
        }}
      </li>
      <li>
        all rejected:
        {{if
          (isRejected (promiseAll demo.leftPromise demo.rightPromise))
          "yes"
          "no"
        }}
      </li>
    </ul>

    <h2>promise-hash Helper</h2>
    <ul>
      <li>
        hash pending:
        {{if
          (isPending
            (promiseHash left=demo.leftPromise right=demo.rightPromise)
          )
          "yes"
          "no"
        }}
      </li>
      <li>
        hash fulfilled:
        {{if
          (isFulfilled
            (promiseHash left=demo.leftPromise right=demo.rightPromise)
          )
          "yes"
          "no"
        }}
      </li>
      <li>
        hash rejected:
        {{if
          (isRejected
            (promiseHash left=demo.leftPromise right=demo.rightPromise)
          )
          "yes"
          "no"
        }}
      </li>
    </ul>

    <h2>Race Condition Demo</h2>
    <p>
      <button type="button" {{on "click" demo.runRaceDemo}}>Run Race Demo</button>
    </p>
    <ul>
      <li>race pending: {{if (isPending demo.racePromise) "yes" "no"}}</li>
      <li>race fulfilled: {{if (isFulfilled demo.racePromise) "yes" "no"}}</li>
      <li>race value: {{awaitHelper demo.racePromise}}</li>
    </ul>
  </main>
</template>
