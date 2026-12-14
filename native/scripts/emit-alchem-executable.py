#!/usr/bin/env python3
"""Save an executable's bytes in place, all at once (atomic_save): what the
scripts that publish a compiler write it with."""
import os
from pathlib import Path
import tempfile

def atomic_save(output,data):
    temporary=None
    try:
        with tempfile.NamedTemporaryFile(prefix='.alchem-image-',dir=output.parent,delete=False) as file:
            temporary=Path(file.name)
            file.write(data)
            os.fchmod(file.fileno(),0o700)
        os.replace(temporary,output)
    finally:
        if temporary is not None:temporary.unlink(missing_ok=True)
