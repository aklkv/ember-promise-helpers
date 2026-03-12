import awaitHelperDefinition from './helpers/await.ts';
import isFulfilledDefinition from './helpers/is-fulfilled.ts';
import isPendingDefinition from './helpers/is-pending.ts';
import isRejectedDefinition from './helpers/is-rejected.ts';
import promiseAllDefinition from './helpers/promise-all.ts';
import promiseHashDefinition from './helpers/promise-hash.ts';
import promiseRejectedReasonDefinition from './helpers/promise-rejected-reason.ts';

type AwaitedValue<T> = T extends PromiseLike<infer U> ? AwaitedValue<U> : T;

type AwaitHelperFn = {
  <T>(value: PromiseLike<T>): AwaitedValue<T> | null;
  <T>(value: T): T;
};

type IsPendingFn = <T>(value: T | PromiseLike<T>) => boolean;
type IsFulfilledFn = <T>(value: T | PromiseLike<T>) => boolean | null;
type IsRejectedFn = <T>(value: T | PromiseLike<T>) => boolean | null;
type PromiseRejectedReasonFn = <T>(value: T | PromiseLike<T>) => unknown;

type PromiseAllFn = {
  <T extends readonly unknown[]>(
    ...values: T
  ): Promise<{
    [K in keyof T]: AwaitedValue<T[K]>;
  }>;
  <T extends readonly unknown[]>(
    values: T,
  ): Promise<{
    [K in keyof T]: AwaitedValue<T[K]>;
  }>;
};

type PromiseHashFn = <T extends Record<string, unknown>>(
  hash: T,
) => Promise<{ [K in keyof T]: AwaitedValue<T[K]> }>;

export const awaitHelper = awaitHelperDefinition as unknown as AwaitHelperFn;
export const isPending = isPendingDefinition as unknown as IsPendingFn;
export const isFulfilled = isFulfilledDefinition as unknown as IsFulfilledFn;
export const isRejected = isRejectedDefinition as unknown as IsRejectedFn;
export const promiseAll = promiseAllDefinition as unknown as PromiseAllFn;
export const promiseHash = promiseHashDefinition as unknown as PromiseHashFn;
export const promiseRejectedReason =
  promiseRejectedReasonDefinition as unknown as PromiseRejectedReasonFn;
