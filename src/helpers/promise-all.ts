import Helper from '@ember/component/helper';

interface PromiseAllHelperSignature {
  Args: {
    Positional: unknown[];
    Named: Record<string, never>;
  };
  Return: Promise<unknown[]>;
}

export default class PromiseAllHelper extends Helper<PromiseAllHelperSignature> {
  compute(params: PromiseAllHelperSignature['Args']['Positional']) {
    const args = Array.isArray(params[0]) ? (params[0] as unknown[]) : params;

    return Promise.all(args);
  }
}
