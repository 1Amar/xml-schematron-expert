# XML/XSD/Schematron Expert - Claude Code Plugin

A comprehensive Claude Code plugin for working with XML technologies including XSD schemas, Schematron validation, XSLT transformations, and e-invoicing standards (UBL, PEPPOL, EN16931).

## Features

- **XML Validation**: Well-formedness checks, XSD validation
- **XSD Schema Design**: Type system, patterns, best practices
- **Schematron Rules**: Business rule validation with XPath
- **XSLT Transformations**: XML conversion and restructuring
- **E-Invoicing Standards**: UBL, PEPPOL BIS, EN16931, ZUGFeRD/Factur-X
- **Namespace Handling**: Troubleshooting and best practices

## Installation

### Option 1: Via Plugin Marketplace

If you have a marketplace configured:

```bash
# In Claude Code CLI
/plugin marketplace add 1Amar/xml-schematron-expert
/plugin install xml-schematron-expert@1Amar
```

### Option 2: Direct Installation

Clone the repository and install:

```bash
# Clone the plugin
git clone https://github.com/1Amar/xml-schematron-expert.git

# Install in Claude Code
claude --plugin-dir ./xml-schematron-expert
```

### Option 3: Copy to Local Skills

Copy the `skills/xml-schematron-expert` directory to your project's `.claude/skills/` or your personal `~/.claude/skills/` directory.

```bash
# Clone and copy skills
git clone https://github.com/1Amar/xml-schematron-expert.git
cp -r xml-schematron-expert/skills/xml-schematron-expert ~/.claude/skills/
```

## Usage

The skill is automatically triggered when you ask Claude questions about:

- XML validation or well-formedness
- XSD schema creation or debugging
- Schematron business rules
- XSLT transformations
- Namespace issues
- E-invoicing (UBL, PEPPOL, etc.)

**Example prompts:**
- "Validate this XML against the XSD schema"
- "Create a Schematron rule to check that totals match line items"
- "Why is my namespace not matching?"
- "Convert this XML to a different format using XSLT"
- "Create a PEPPOL BIS 3.0 compliant invoice"

## Contents

```
xml-schematron-expert/
├── .claude-plugin/
│   └── plugin.json           # Plugin manifest
├── skills/
│   └── xml-schematron-expert/
│       ├── SKILL.md          # Main skill file
│       ├── xsd-reference.md  # XSD type system
│       ├── schematron-reference.md
│       ├── xpath-reference.md
│       ├── xslt-reference.md
│       ├── namespace-guide.md
│       ├── xml-standards-guide.md  # UBL, PEPPOL, etc.
│       └── examples/
│           ├── sample-invoice.xml
│           ├── invoice.xsd
│           └── invoice-rules.sch
├── README.md
└── LICENSE
```

## Reference Guides

| Guide | Description |
|-------|-------------|
| **SKILL.md** | Quick reference, common patterns, workflow guidelines |
| **xsd-reference.md** | Complete XSD type system, facets, complex types |
| **schematron-reference.md** | Schematron elements, XPath patterns, SVRL output |
| **xpath-reference.md** | XPath expressions, functions, operators |
| **xslt-reference.md** | XSLT templates, transformations, version differences |
| **namespace-guide.md** | Namespace declaration, troubleshooting |
| **xml-standards-guide.md** | UBL, PEPPOL, EN16931, ZUGFeRD, code lists |

## Requirements

- Claude Code CLI
- For validation commands: `xmllint` (Linux/Mac) or Java-based tools (Saxon, ph-schematron)

## Author

**Amar Pattanshetti**
- GitHub: [@1Amar](https://github.com/1Amar)
- Location: Pune
- Email: amarpro.signin@gmail.com

## License

MIT License - See [LICENSE](LICENSE) for details.

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Changelog

### v1.0.0
- Initial release
- XSD, Schematron, XSLT, XPath reference guides
- E-invoicing standards (UBL, PEPPOL, EN16931, ZUGFeRD)
- Example files (XML, XSD, Schematron)
