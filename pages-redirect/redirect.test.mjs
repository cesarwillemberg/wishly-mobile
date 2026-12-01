import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import test from 'node:test';

const { wishlyTarget, SITE } = createRequire(import.meta.url)('./redirect.js');
const OLD = 'https://cesarwillemberg.github.io/wishly-mobile/';

test('hash routes keep their hash, so the new site can route them', () => {
  assert.equal(wishlyTarget(`${OLD}#/l/hvLUQjB`), `${SITE}/#/l/hvLUQjB`);
  assert.equal(wishlyTarget(`${OLD}#/c/Ab12cde`), `${SITE}/#/c/Ab12cde`);
  assert.equal(wishlyTarget(`${OLD}#/list/abc-123`), `${SITE}/#/list/abc-123`);
  assert.equal(wishlyTarget(`${OLD}#/configuracoes`), `${SITE}/#/configuracoes`);
});

test('the old bookmarklet keeps its url and title inside the hash', () => {
  const href = `${OLD}#/compartilhar?url=https%3A%2F%2Floja.example%2Ffone&title=Fone%20Bluetooth`;
  assert.equal(
    wishlyTarget(href),
    `${SITE}/#/compartilhar?url=https%3A%2F%2Floja.example%2Ffone&title=Fone%20Bluetooth`,
  );
});

test('the old share target query becomes a /compartilhar link', () => {
  assert.equal(
    wishlyTarget(`${OLD}?url=https%3A%2F%2Floja.example%2Ff&title=Fone&junk=1`),
    `${SITE}/compartilhar?url=https%3A%2F%2Floja.example%2Ff&title=Fone`,
  );
  assert.equal(
    wishlyTarget(`${OLD}?text=Veja%20https%3A%2F%2Floja.example%2Ff`),
    `${SITE}/compartilhar?text=Veja+https%3A%2F%2Floja.example%2Ff`,
  );
});

test('anything else goes to the home page and drops the update stamp', () => {
  assert.equal(wishlyTarget(OLD), `${SITE}/`);
  assert.equal(wishlyTarget(`${OLD}?atualizado=123`), `${SITE}/`);
  assert.equal(wishlyTarget(`${OLD}qualquer/coisa`), `${SITE}/`);
});

test('a hostile hash cannot change the destination host', () => {
  const target = wishlyTarget(`${OLD}#/..//evil.example`);
  assert.equal(new URL(target).origin, SITE);
  assert.equal(new URL(wishlyTarget(`${OLD}?url=//evil.example`)).origin, SITE);
});
