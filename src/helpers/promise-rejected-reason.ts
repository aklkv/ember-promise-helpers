import AwaitHelper from './await.ts';

export default class PromiseRejectedReasonHelper extends AwaitHelper {
  compute([maybePromise]: [unknown]) {
    return this.ensureLatestPromise(maybePromise, (promise) => {
      void promise.then(
        () => {
          this.setValue(null, maybePromise);
        },
        (reason) => {
          this.setValue(reason, maybePromise);
        },
      );
    });
  }
}
