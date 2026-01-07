# XML Namespace Guide

## What Are Namespaces?

XML namespaces prevent element name conflicts when combining XML documents from different sources. A namespace is identified by a URI (doesn't need to be a real URL).

## Declaring Namespaces

### Default Namespace
Applies to element and all descendants without prefix:
```xml
<Invoice xmlns="http://example.com/invoice">
  <InvoiceNumber>INV-001</InvoiceNumber>  <!-- In namespace -->
  <LineItem>                               <!-- In namespace -->
    <Description>Widget</Description>      <!-- In namespace -->
  </LineItem>
</Invoice>
```

### Prefixed Namespace
Requires prefix on elements:
```xml
<inv:Invoice xmlns:inv="http://example.com/invoice">
  <inv:InvoiceNumber>INV-001</inv:InvoiceNumber>
  <inv:LineItem>
    <inv:Description>Widget</inv:Description>
  </inv:LineItem>
</inv:Invoice>
```

### Multiple Namespaces
```xml
<inv:Invoice xmlns:inv="http://example.com/invoice"
             xmlns:cust="http://example.com/customer"
             xmlns:prod="http://example.com/product">
  <inv:InvoiceNumber>INV-001</inv:InvoiceNumber>
  <cust:Customer>
    <cust:Name>ACME Corp</cust:Name>
  </cust:Customer>
  <inv:LineItems>
    <inv:LineItem>
      <prod:ProductCode>WIDGET-01</prod:ProductCode>
    </inv:LineItem>
  </inv:LineItems>
</inv:Invoice>
```

### Mixed Default and Prefixed
```xml
<Invoice xmlns="http://example.com/invoice"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://example.com/invoice invoice.xsd">
  <InvoiceNumber>INV-001</InvoiceNumber>
</Invoice>
```

## Common Standard Namespaces

| Prefix | Namespace URI | Purpose |
|--------|--------------|---------|
| `xs` / `xsd` | http://www.w3.org/2001/XMLSchema | XSD schema elements |
| `xsi` | http://www.w3.org/2001/XMLSchema-instance | Schema instance attributes |
| `xsl` | http://www.w3.org/1999/XSL/Transform | XSLT stylesheets |
| `xlink` | http://www.w3.org/1999/xlink | XML linking |
| `xml` | http://www.w3.org/XML/1998/namespace | Built-in (xml:lang, xml:space) |
| `xmlns` | http://www.w3.org/2000/xmlns/ | Namespace declarations |
| `sch` | http://purl.oclc.org/dsdl/schematron | Schematron |
| `svrl` | http://purl.oclc.org/dsdl/svrl | Schematron output |

## Namespaces in XSD

### Target Namespace
```xml
<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"
           targetNamespace="http://example.com/invoice"
           xmlns:inv="http://example.com/invoice"
           elementFormDefault="qualified"
           attributeFormDefault="unqualified">

  <xs:element name="Invoice" type="inv:InvoiceType"/>

  <xs:complexType name="InvoiceType">
    <xs:sequence>
      <xs:element name="InvoiceNumber" type="xs:string"/>
    </xs:sequence>
  </xs:complexType>
</xs:schema>
```

### Key Schema Attributes
| Attribute | Value | Effect |
|-----------|-------|--------|
| `elementFormDefault` | qualified | Child elements need namespace |
| `elementFormDefault` | unqualified | Only root needs namespace |
| `attributeFormDefault` | qualified | Attributes need namespace |
| `attributeFormDefault` | unqualified | Attributes don't need namespace (default) |

### No Target Namespace (Chameleon Schema)
```xml
<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">
  <!-- Takes namespace of including schema -->
  <xs:complexType name="AddressType">
    <xs:sequence>
      <xs:element name="Street" type="xs:string"/>
    </xs:sequence>
  </xs:complexType>
</xs:schema>
```

### Including vs Importing

**Include** (same or no namespace):
```xml
<xs:include schemaLocation="common-types.xsd"/>
```

**Import** (different namespace):
```xml
<xs:import namespace="http://example.com/customer"
           schemaLocation="customer.xsd"/>
```

## Namespaces in Schematron

### Declaring Namespaces
```xml
<sch:schema xmlns:sch="http://purl.oclc.org/dsdl/schematron"
            queryBinding="xslt2">

  <sch:ns prefix="inv" uri="http://example.com/invoice"/>
  <sch:ns prefix="cust" uri="http://example.com/customer"/>

  <sch:pattern>
    <sch:rule context="inv:Invoice">
      <sch:assert test="inv:InvoiceNumber">
        Invoice number required
      </sch:assert>
    </sch:rule>
  </sch:pattern>
</sch:schema>
```

### Default Namespace Pitfall
XPath doesn't have a default namespace concept - you must always use prefixes:

```xml
<!-- WRONG - won't match namespaced elements -->
<sch:rule context="Invoice">

<!-- CORRECT - use declared prefix -->
<sch:ns prefix="inv" uri="http://example.com/invoice"/>
<sch:rule context="inv:Invoice">
```

### Matching Elements in Any Namespace
```xml
<!-- Match element regardless of namespace -->
<sch:rule context="*[local-name()='Invoice']">

<!-- Match with specific local name and namespace -->
<sch:rule context="*[local-name()='Invoice' and namespace-uri()='http://example.com/invoice']">
```

## Namespace Troubleshooting

### Problem: "Element not found" but it exists

**Cause**: Namespace mismatch

**Example**:
```xml
<!-- Document has namespace -->
<Invoice xmlns="http://example.com/invoice">
  <InvoiceNumber>123</InvoiceNumber>
</Invoice>
```

```xml
<!-- Schematron missing namespace declaration -->
<sch:rule context="Invoice">  <!-- Won't match! -->
```

**Solution**:
```xml
<sch:ns prefix="inv" uri="http://example.com/invoice"/>
<sch:rule context="inv:Invoice">  <!-- Now matches -->
```

### Problem: XPath returns empty despite visible data

**Cause**: Default namespace not used in XPath

**Solution**: Always use prefixed namespaces in XPath:
```xml
<sch:ns prefix="def" uri="http://example.com/default"/>
<sch:assert test="def:ChildElement">...</sch:assert>
```

### Problem: Schema validation fails with namespace error

**Cause**: `elementFormDefault` mismatch

**Check**:
1. Schema has `elementFormDefault="qualified"` → XML needs namespace on all elements
2. Schema has `elementFormDefault="unqualified"` → XML only needs namespace on root

### Problem: "Prefix not bound" error

**Cause**: Using prefix without declaration

**Solution**: Add namespace declaration:
```xml
<root xmlns:prefix="http://example.com/ns">
  <prefix:element>...</prefix:element>
</root>
```

### Problem: Two documents won't combine

**Cause**: Conflicting default namespaces

**Solution**: Use prefixed namespaces:
```xml
<combined xmlns:doc1="http://example.com/doc1"
          xmlns:doc2="http://example.com/doc2">
  <doc1:content>...</doc1:content>
  <doc2:content>...</doc2:content>
</combined>
```

## XPath Functions for Namespaces

### Get Local Name (without prefix)
```xpath
local-name()                    <!-- Current element -->
local-name(//Invoice)           <!-- Specific element -->
*[local-name()='Invoice']       <!-- Match by local name -->
```

### Get Namespace URI
```xpath
namespace-uri()                 <!-- Current element -->
namespace-uri(//inv:Invoice)    <!-- Specific element -->
*[namespace-uri()='http://example.com/invoice']  <!-- Match by namespace -->
```

### Get Prefix
```xpath
prefix-from-QName(node-name(.)) <!-- XPath 2.0+ -->
```

### Namespace Wildcard
```xpath
*:Invoice                       <!-- Any namespace, local name 'Invoice' -->
```

## Best Practices

### 1. Be Consistent
Choose either default or prefixed namespaces for your documents and stick with it.

### 2. Use Meaningful Prefixes
```xml
<!-- Good -->
xmlns:inv="http://example.com/invoice"
xmlns:cust="http://example.com/customer"

<!-- Avoid -->
xmlns:ns1="http://example.com/invoice"
xmlns:ns2="http://example.com/customer"
```

### 3. Declare Once at Root
```xml
<!-- Good - declare at root -->
<Invoice xmlns="http://example.com/invoice"
         xmlns:cust="http://example.com/customer">
  <cust:Customer>...</cust:Customer>
</Invoice>

<!-- Avoid - scattered declarations -->
<Invoice xmlns="http://example.com/invoice">
  <Customer xmlns:cust="http://example.com/customer">  <!-- Messy -->
  </Customer>
</Invoice>
```

### 4. Use elementFormDefault="qualified"
Makes validation more predictable:
```xml
<xs:schema elementFormDefault="qualified" ...>
```

### 5. Document Your Namespaces
Keep a reference of namespaces used in your system:

| Namespace | Prefix | Purpose | Schema |
|-----------|--------|---------|--------|
| http://example.com/invoice | inv | Invoice documents | invoice.xsd |
| http://example.com/customer | cust | Customer data | customer.xsd |

### 6. Version Your Namespaces
Include version in namespace URI when schema evolves incompatibly:
```xml
xmlns="http://example.com/invoice/v1"
xmlns="http://example.com/invoice/v2"
```

## Namespace Scope

Namespaces are scoped to their declaration element and descendants:

```xml
<root>
  <!-- No namespace here -->
  <child xmlns="http://example.com/ns">
    <!-- Namespace applies here -->
    <grandchild>
      <!-- And here -->
    </grandchild>
  </child>
  <!-- No namespace here again -->
</root>
```

### Undeclaring Default Namespace
```xml
<Invoice xmlns="http://example.com/invoice">
  <InvoiceNumber>123</InvoiceNumber>
  <RawData xmlns="">
    <!-- No namespace here -->
    <item>raw data</item>
  </RawData>
</Invoice>
```

## Instance Document Schema Location

### Single Schema
```xml
<Invoice xmlns="http://example.com/invoice"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://example.com/invoice invoice.xsd">
```

### Multiple Schemas
```xml
<root xmlns="http://example.com/main"
      xmlns:other="http://example.com/other"
      xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
      xsi:schemaLocation="
        http://example.com/main main.xsd
        http://example.com/other other.xsd">
```

### No Namespace Schema
```xml
<root xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
      xsi:noNamespaceSchemaLocation="schema.xsd">
```
