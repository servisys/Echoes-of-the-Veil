"""Text files get Unix line ends on Windows too: their content is hashed and published."""
import pathlib

_write = pathlib.Path.write_text


def write_text(self, data, encoding=None, errors=None, newline='\n'):
    return _write(self, data, encoding=encoding, errors=errors, newline=newline)


pathlib.Path.write_text = write_text
