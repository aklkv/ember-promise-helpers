import Helper from '@ember/component/helper';

type MaybePromise<T> =
  | T
  | Promise<T>
  | { then: (onFulfilled: (value: T) => unknown) => unknown };

interface AwaitHelperSignature {
  Args: {
    Positional: [MaybePromise<unknown>];
    Named: Record<string, never>;
  };
  Return: unknown;
}

export default class AwaitHelper extends Helper<AwaitHelperSignature> {
  valueBeforeSettled: unknown = null;
  #promise: unknown = null;
  #value: unknown = null;
  #wasSettled = false;

  compute([maybePromise]: AwaitHelperSignature['Args']['Positional']) {
    if (
      !maybePromise ||
      typeof (maybePromise as { then?: unknown }).then !== 'function'
    ) {
      return maybePromise;
    }

    return this.ensureLatestPromise(maybePromise, (promise) => {
      void promise.then(
        (value) => {
          this.setValue(value, maybePromise);
        },
        () => {
          this.setValue(null, maybePromise);
        },
      );
    });
  }

  ensureLatestPromise(
    promise: unknown,
    callback: (promise: Promise<unknown>) => void | Promise<void>,
  ) {
    if (this.#wasSettled && promise === this.#promise) {
      return this.#value;
    }

    this.#unsettle();
    this.#promise = promise;
    void callback.call(this, Promise.resolve(promise));

    return this.valueBeforeSettled;
  }

  #settle(promise: unknown) {
    if (this.allowUpdates(promise)) {
      this.#wasSettled = true;
      this.recompute();
    }
  }

  #unsettle() {
    this.#wasSettled = false;
    this.#promise = null;
  }

  setValue(value: unknown, promise: unknown) {
    if (this.allowUpdates(promise)) {
      this.#value = value;
      this.#settle(promise);
    }
  }

  allowUpdates(promise: unknown) {
    return this.#promise === promise;
  }
}
