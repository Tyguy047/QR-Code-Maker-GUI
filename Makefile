.PHONY: build build-linux setup sign check zip notarize unzip staple validate clean

APP_NAME := QR Code Maker

build:
	pyinstaller --windowed --onedir --name "$(APP_NAME)" --icon icon.icns \
	--osx-bundle-identifier "com.tylercaselli.qr-code-maker" \
	main.py

build-linux:
	pyinstaller --windowed --onefile --name "$(APP_NAME)" --icon icon.png main.py

# Best if used with Python 3.14.3
setup:
	pip install -r requirements.txt

sign:
	codesign --deep --force --verify --verbose \
	--options runtime \
	--sign "Developer ID Application: $(DEV_ID)" \
	"dist/$(APP_NAME).app"

check:
	codesign --verify --deep --strict --verbose=2 "dist/$(APP_NAME).app" && spctl --assess --verbose=2 "dist/$(APP_NAME).app"

zip:
	ditto -c -k --keepParent "dist/$(APP_NAME).app" "$(APP_NAME).zip"

notarize:
	xcrun notarytool submit "$(APP_NAME).zip" \
  --apple-id "$(APPLE_ID)" \
  --team-id "$(TEAM_ID)" \
  --password "$(APP_PW)" \
  --wait

unzip:
	unzip "$(APP_NAME).zip"

staple:
	xcrun stapler staple "dist/$(APP_NAME).app"

validate:
	xcrun stapler validate "dist/$(APP_NAME).app" && spctl -a -vvv -t install "dist/$(APP_NAME).app"

clean:
	rm -rf *.spec dist build *.app *.zip