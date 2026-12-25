// swift-tools-version:6.2

import PackageDescription

let package = Package(
	name: "libssh2-swiftpm",
	platforms: [
		.iOS(.v17)
	],
	products: [
		.library(name: "CLibSSH2", targets: ["CLibSSH2"])
	],
	targets: [
		.target(
			name: "COpenSSL",
			// The C and include files among them are included by other source files.
			exclude: [
				"LICENSE.txt",
				"crypto/LPdir_unix.c",
				"providers/decoders.inc",
				"providers/encoders.inc",
				"providers/implementations/ciphers/cipher_aes_cts.inc",
				"providers/implementations/keymgmt/ec_kmgmt_imexport.inc",
				"providers/stores.inc"
			],
			resources: [
				.copy("PrivacyInfo.xcprivacy")
			],
			cSettings: [
				.headerSearchPath("."),
				.headerSearchPath("private_include"),
				.headerSearchPath("providers/common/include"),
				.headerSearchPath("providers/implementations/include"),
				.headerSearchPath("providers/fips/include"),
				.headerSearchPath("crypto"),
				.headerSearchPath("crypto/modes"),
				.define("NDEBUG"),
				// Without it, the portable AES looks up its tables at positions that depend on the key.
				.define("OPENSSL_AES_CONST_TIME"),
				.define("OPENSSL_BUILDING_OPENSSL"),
				.define("OPENSSLDIR", to: "\"/nonexistent\""),
				.define("ENGINESDIR", to: "\"/nonexistent\""),
				.define("MODULESDIR", to: "\"/nonexistent\""),
				.define("_REENTRANT")
			]
		),
		.target(
			name: "CLibSSH2",
			dependencies: ["COpenSSL"],
			// blowfish.c is included by bcrypt_pbkdf.c.
			exclude: [
				"COPYING",
				"blowfish.c"
			],
			cSettings: [
				.define("HAVE_CONFIG_H"),
				.define("LIBSSH2_OPENSSL"),
				.define("NDEBUG")
			]
		)
	]
)
