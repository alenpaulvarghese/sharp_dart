.PHONY: help dry-run dry-run-sharp dry-run-flutter publish-sharp publish-flutter publish

help:
	@echo "Targets:"
	@echo "  make dry-run          Dry-run publish for sharp_dart and flutter_sharp"
	@echo "  make dry-run-sharp    Dry-run publish for sharp_dart"
	@echo "  make dry-run-flutter  Dry-run publish for flutter_sharp"
	@echo "  make publish-sharp    Publish sharp_dart to pub.dev"
	@echo "  make publish-flutter  Publish flutter_sharp to pub.dev"
	@echo "  make publish          Publish sharp_dart, then flutter_sharp"

dry-run-sharp:
	cd packages/sharp_dart && dart pub publish --dry-run

dry-run-flutter:
	cd packages/flutter_sharp && dart pub publish --dry-run

dry-run: dry-run-sharp dry-run-flutter

publish-sharp:
	cd packages/sharp_dart && dart pub publish

publish-flutter:
	cd packages/flutter_sharp && dart pub publish

publish: publish-sharp publish-flutter
