import unittest,tempfile
from pathlib import Path
from engine import frame,render
class Tests(unittest.TestCase):
    def test_size(self):self.assertEqual(frame(0,"Acenar","").size,(360,640))
    def test_motion(self):self.assertNotEqual(frame(0,"Acenar","").tobytes(),frame(.4,"Acenar","").tobytes())
    def test_export(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/"test.mp4";render(p,"Acenar","Teste",1);self.assertGreater(p.stat().st_size,1000)
