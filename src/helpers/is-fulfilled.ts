import AwaitHelper from './await.ts';

export default class IsFulfilledHelper extends AwaitHelper {
  compute([maybePromise]: [unknown]) {
    return this.ensureLatestPromise(maybePromise, (promise) => {
      void promise.then(
        () => {
          this.setValue(true, maybePromise);
        },
        () => {
          this.setValue(false, maybePromise);
        },
      );
    });
  }
}
