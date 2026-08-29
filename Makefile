# Install is handled by dotbot now: run ./install instead.
# These targets are just dev-time cleanup helpers.
info:
		find . -regex .+~
		find . -name *.swp
del:
		find . -regex .+~ -delete
		find . -name *.swp -delete
