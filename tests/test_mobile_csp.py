"""Guard browser test predicates against the application's strict CSP."""
import ast,re,unittest
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
CALLBACK=re.compile(r'^\s*(?:\([^)]*\)|[\w$]+)\s*=>|^\s*(?:async\s+)?function\b')

def predicates(source):
    for node in ast.walk(ast.parse(source)):
        if not isinstance(node,ast.Call) or not isinstance(node.func,ast.Attribute) or node.func.attr!='wait_for_function':
            continue
        if node.args and isinstance(node.args[0],ast.Constant) and isinstance(node.args[0].value,str):
            yield node.lineno,node.args[0].value

class MobileCSPTests(unittest.TestCase):
    def test_callbacks_not_raw_eval_strings(self):
        failures=[]
        for path in sorted((ROOT/'tests').glob('shadow-siege-*.py')):
            for line,predicate in predicates(path.read_text()):
                if not CALLBACK.match(predicate):
                    failures.append(f'{path.name}:{line}: {predicate}')
        self.assertEqual(failures,[],'Use a JavaScript callback, not a raw eval expression under strict CSP.')

    def test_csp_not_relaxed_for_tests(self):
        html=(ROOT/'assets/web/index.html').read_text()
        policy=re.search(r'http-equiv="Content-Security-Policy" content="([^"]+)"',html)
        self.assertIsNotNone(policy)
        script=next(part.strip() for part in policy.group(1).split(';') if part.strip().startswith('script-src '))
        self.assertEqual(script,"script-src 'self'")
        self.assertFalse(CALLBACK.match('window.binderDrawn&&window.bindMark'))
        self.assertTrue(CALLBACK.match('()=>window.binderDrawn&&window.bindMark'))

if __name__=='__main__':
    unittest.main()
