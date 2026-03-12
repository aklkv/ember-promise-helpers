import Helper from '@ember/component/helper';

interface PromiseHashHelperSignature {
  Args: {
    Positional: [];
    Named: Record<string, unknown>;
  };
  Return: Promise<Record<string, unknown>>;
}

export default class PromiseHashHelper extends Helper<PromiseHashHelperSignature> {
  compute(
    _params: PromiseHashHelperSignature['Args']['Positional'],
    hash: PromiseHashHelperSignature['Args']['Named'],
  ) {
    const entries = Object.entries(hash);

    return Promise.all(
      entries.map(async ([key, value]) => [key, await value] as const),
    ).then((resolvedEntries) => Object.fromEntries(resolvedEntries));
  }
}
