from pathlib import Path
import re,subprocess
root=Path(__file__).resolve().parents[1]
page=root/'B&G/index.html'
for path in re.findall(r'(?:src|href)="(\.\./(?:styles|modules|assets)/[^" ]+)"',page.read_text()):
 assert (page.parent/path).is_file(),path
for p in (root/'modules').glob('*.js'):subprocess.run(['node','--check',str(p)],check=True)
print('Referências locais e sintaxe dos módulos OK')
