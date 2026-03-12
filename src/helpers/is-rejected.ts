import AwaitHelper from './await.ts';

export default class IsRejectedHelper extends AwaitHelper {
  compute([maybePromise]: [unknown]) {
    return this.ensureLatestPromise(maybePromise, (promise) => {
      void promise.then(
        () => {
          this.setValue(false, maybePromise);
        },
        () => {
          this.setValue(true, maybePromise);
        },
      );
    });
  }
}
