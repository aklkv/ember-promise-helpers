import AwaitHelper from './await.ts';

export default class IsPendingHelper extends AwaitHelper {
  valueBeforeSettled = true;

  compute([maybePromise]: [unknown]) {
    return this.ensureLatestPromise(maybePromise, (promise) => {
      void promise.then(
        () => {
          this.setValue(false, maybePromise);
        },
        () => {
          this.setValue(false, maybePromise);
        },
      );
    });
  }
}
