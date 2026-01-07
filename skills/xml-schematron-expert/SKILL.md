---
name: xml-schematron-expert
description: Expert XML, XSD schema, and Schematron validation specialist. Use when working with XML files, creating or validating XSD schemas, writing Schematron business rules, fixing XML namespace issues, transforming XML with XSLT, or debugging XML validation errors.
allowed-tools: Read, Write, Grep, Glob, Bash
---

# XML/XSD/Schematron Expert

## Overview

This skill provides comprehensive expertise for working with XML technologies:
- **XML parsing & validation**: Well-formedness checks, XSD/DTD validation
- **XSD schema design**: Creating, reviewing, and debugging XML schemas
- **Schematron rules**: Business rule validation beyond XSD capabilities
- **Namespace handling**: Declaration, resolution, and troubleshooting
- **XSLT transformation**: XML conversion and restructuring

## Quick Reference

### XML Well-Formedness Checklist
1. Single root element
2. All tags properly closed (`<element></element>` or `<element/>`)
3. Proper nesting (no overlapping tags)
4. Attribute values in quotes
5. Special characters escaped: `&lt;` `&gt;` `&amp;` `&quot;` `&apos;`
6. Valid XML declaration: `<?xml version="1.0" encoding="UTF-8"?>`

### Common XSD Data Types
| Type | Description | Example |
|------|-------------|---------|
| `xs:string` | Character data | "Hello World" |
| `xs:integer` | Whole numbers | 42 |
| `xs:decimal` | Decimal numbers | 3.14 |
| `xs:boolean` | true/false | true |
| `xs:date` | ISO date | 2024-01-15 |
| `xs:dateTime` | ISO datetime | 2024-01-15T10:30:00 |
| `xs:time` | ISO time | 10:30:00 |
| `xs:duration` | ISO duration | P1Y2M3D |
| `xs:anyURI` | URI/URL | https://example.com |

## Validation Approaches

### 1. XML Well-Formedness (No Schema)
Check basic XML syntax without schema validation:
```bash
# Linux/Mac
xmllint --noout document.xml

# Windows PowerShell
[xml](Get-Content document.xml)
```

### 2. XSD Schema Validation
Validate XML against XSD schema:
```bash
# Linux/Mac
xmllint --noout --schema schema.xsd document.xml

# Java (using Saxon or Xerces)
java -cp xerces.jar org.apache.xerces.parsers.SAXParser -v -s schema.xsd document.xml
```

### 3. Schematron Validation
For business rules that XSD cannot express:
```bash
# Using xmllint (if Schematron support compiled in)
xmllint --schematron rules.sch document.xml

# Using Java SchXslt or ph-schematron
java -jar ph-schematron.jar -s rules.sch -i document.xml
```

## XSD Schema Design Patterns

### Simple Element with Restrictions
```xml
<xs:element name="email">
  <xs:simpleType>
    <xs:restriction base="xs:string">
      <xs:pattern value="[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}"/>
    </xs:restriction>
  </xs:simpleType>
</xs:element>
```

### Complex Type with Sequence
```xml
<xs:complexType name="AddressType">
  <xs:sequence>
    <xs:element name="Street" type="xs:string"/>
    <xs:element name="City" type="xs:string"/>
    <xs:element name="PostalCode" type="xs:string"/>
    <xs:element name="Country" type="xs:string"/>
  </xs:sequence>
</xs:complexType>
```

### Optional and Repeating Elements
```xml
<xs:element name="Items">
  <xs:complexType>
    <xs:sequence>
      <xs:element name="Item" type="ItemType" minOccurs="0" maxOccurs="unbounded"/>
    </xs:sequence>
  </xs:complexType>
</xs:element>
```

### Choice (Alternative Elements)
```xml
<xs:complexType name="ContactType">
  <xs:choice>
    <xs:element name="Email" type="xs:string"/>
    <xs:element name="Phone" type="xs:string"/>
    <xs:element name="Fax" type="xs:string"/>
  </xs:choice>
</xs:complexType>
```

### Extension (Inheritance)
```xml
<xs:complexType name="EmployeeType">
  <xs:complexContent>
    <xs:extension base="PersonType">
      <xs:sequence>
        <xs:element name="EmployeeId" type="xs:string"/>
        <xs:element name="Department" type="xs:string"/>
      </xs:sequence>
    </xs:extension>
  </xs:complexContent>
</xs:complexType>
```

## Schematron Patterns

### Basic Assertion
```xml
<sch:schema xmlns:sch="http://purl.oclc.org/dsdl/schematron">
  <sch:pattern id="basic-checks">
    <sch:rule context="Invoice">
      <sch:assert test="InvoiceNumber">
        Invoice must have an InvoiceNumber
      </sch:assert>
    </sch:rule>
  </sch:pattern>
</sch:schema>
```

### Conditional Validation
```xml
<sch:rule context="Payment">
  <sch:assert test="not(Method = 'CreditCard') or CardNumber">
    Credit card payments require CardNumber
  </sch:assert>
</sch:rule>
```

### Cross-Element Validation
```xml
<sch:rule context="Order">
  <sch:assert test="ShipDate >= OrderDate">
    Ship date cannot be before order date
  </sch:assert>
</sch:rule>
```

### Sum/Calculation Validation
```xml
<sch:rule context="Invoice">
  <sch:assert test="abs(sum(LineItem/Amount) - TotalAmount) &lt; 0.01">
    Sum of line items must equal total amount
  </sch:assert>
</sch:rule>
```

### Uniqueness Check
```xml
<sch:rule context="Items">
  <sch:assert test="count(Item/Id) = count(distinct-values(Item/Id))">
    Item IDs must be unique
  </sch:assert>
</sch:rule>
```

## Namespace Handling

### Declaring Namespaces
```xml
<!-- Default namespace -->
<Invoice xmlns="http://example.com/invoice">
  <LineItem>...</LineItem>
</Invoice>

<!-- Prefixed namespace -->
<inv:Invoice xmlns:inv="http://example.com/invoice">
  <inv:LineItem>...</inv:LineItem>
</inv:Invoice>

<!-- Multiple namespaces -->
<Invoice xmlns="http://example.com/invoice"
         xmlns:cust="http://example.com/customer"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
  <cust:Customer>...</cust:Customer>
</Invoice>
```

### XSD with Target Namespace
```xml
<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"
           targetNamespace="http://example.com/invoice"
           xmlns:inv="http://example.com/invoice"
           elementFormDefault="qualified">
  <xs:element name="Invoice" type="inv:InvoiceType"/>
</xs:schema>
```

### Schematron with Namespaces
```xml
<sch:schema xmlns:sch="http://purl.oclc.org/dsdl/schematron">
  <sch:ns prefix="inv" uri="http://example.com/invoice"/>
  <sch:pattern>
    <sch:rule context="inv:Invoice">
      <sch:assert test="inv:InvoiceNumber">
        Invoice must have an InvoiceNumber
      </sch:assert>
    </sch:rule>
  </sch:pattern>
</sch:schema>
```

## Common Issues and Solutions

### Issue: "Element not expected"
**Cause**: Element order doesn't match schema sequence
**Solution**: Check `xs:sequence` order in XSD, reorder XML elements

### Issue: "Namespace prefix not bound"
**Cause**: Using prefix without declaration
**Solution**: Add `xmlns:prefix="namespace-uri"` to element or ancestor

### Issue: "cvc-complex-type.2.4.a"
**Cause**: Invalid child element in complex type
**Solution**: Check schema for allowed child elements

### Issue: Schematron rule not firing
**Cause**: XPath context doesn't match due to namespaces
**Solution**: Declare namespace with `<sch:ns>` and use prefix in XPath

## Workflow Guidelines

### When Creating XSD Schemas
1. Start with sample XML documents
2. Identify reusable types (define as named complexTypes)
3. Use meaningful element and type names
4. Add documentation with `<xs:annotation><xs:documentation>`
5. Consider using `elementFormDefault="qualified"`
6. Test with valid AND invalid documents

### When Writing Schematron Rules
1. Identify business rules that XSD cannot enforce
2. Write clear, actionable error messages
3. Use appropriate XPath 1.0 or 2.0 expressions
4. Group related rules in patterns
5. Test edge cases thoroughly
6. Consider phase-based validation for complex scenarios

### When Debugging XML Issues
1. First check well-formedness (no schema)
2. Then validate against schema
3. Check namespace declarations match schema
4. Verify element/attribute names exactly (case-sensitive)
5. Check for invisible characters (BOM, zero-width spaces)

## Reference Files

For detailed information, see:
- [XSD Reference](xsd-reference.md) - Complete XSD type system and patterns
- [Schematron Reference](schematron-reference.md) - Advanced Schematron patterns and XPath
- [Namespace Guide](namespace-guide.md) - Namespace troubleshooting
- [XPath Reference](xpath-reference.md) - XPath expressions and functions
- [XSLT Reference](xslt-reference.md) - XSLT transformation patterns
- [XML Standards Guide](xml-standards-guide.md) - UBL, PEPPOL, EN16931, ZUGFeRD

## Example Files

Working examples in the `examples/` directory:
- `sample-invoice.xml` - Complete invoice XML document
- `invoice.xsd` - XSD schema with common patterns
- `invoice-rules.sch` - Schematron business rules
