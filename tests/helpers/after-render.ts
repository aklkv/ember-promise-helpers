/* eslint-disable ember/no-runloop */
import { scheduleOnce } from '@ember/runloop';

export default function afterRender<T>(promise: Promise<T>): Promise<void> {
  const handled = promise.then(
    () => undefined,
    () => undefined,
  );

  return handled.finally(() => {
    return new Promise<void>((resolve) => {
      scheduleOnce('afterRender', resolve);
    });
  });
}
