"""Allow `python -m {{PACKAGE_MODULE}}`."""

from {{PACKAGE_MODULE}}.main import main

raise SystemExit(main())
