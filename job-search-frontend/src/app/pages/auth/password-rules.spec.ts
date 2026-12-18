import { passwordProblem } from './password-rules';

describe('passwordProblem', () => {
  it('accepts 12 characters that match', () => {
    expect(passwordProblem('a'.repeat(12), 'a'.repeat(12))).toBeNull();
  });

  it('says what is wrong', () => {
    expect(passwordProblem('a'.repeat(11), 'a'.repeat(11))).toMatch(/at least 12/);
    expect(passwordProblem('a'.repeat(73), 'a'.repeat(73))).toMatch(/72 bytes/);
    expect(passwordProblem('a'.repeat(12), 'b'.repeat(12))).toMatch(/don't match/);
  });
});
