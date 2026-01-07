# Schematron Reference Guide

## What is Schematron?

Schematron is a rule-based validation language for XML that uses XPath expressions. Unlike XSD, Schematron can express:
- Cross-element constraints
- Conditional validation rules
- Business logic validation
- Co-occurrence constraints
- Calculations and comparisons

## Basic Structure

```xml
<?xml version="1.0" encoding="UTF-8"?>
<sch:schema xmlns:sch="http://purl.oclc.org/dsdl/schematron"
            queryBinding="xslt2">

  <!-- Namespace declarations -->
  <sch:ns prefix="inv" uri="http://example.com/invoice"/>

  <!-- Title and documentation -->
  <sch:title>Invoice Validation Rules</sch:title>

  <!-- Validation patterns -->
  <sch:pattern id="basic-rules">
    <sch:rule context="inv:Invoice">
      <sch:assert test="inv:InvoiceNumber">
        Invoice must have an invoice number.
      </sch:assert>
    </sch:rule>
  </sch:pattern>
</sch:schema>
```

## Core Elements

### Schema Element
```xml
<sch:schema xmlns:sch="http://purl.oclc.org/dsdl/schematron"
            queryBinding="xslt2"
            schemaVersion="1.0"
            defaultPhase="all">
```

| Attribute | Description |
|-----------|-------------|
| `queryBinding` | XPath version: xslt (1.0), xslt2 (2.0), xslt3 (3.0) |
| `schemaVersion` | Schema version identifier |
| `defaultPhase` | Default validation phase |

### Pattern Element
Groups related rules together:
```xml
<sch:pattern id="date-rules" name="Date Validation">
  <sch:rule context="...">...</sch:rule>
</sch:pattern>
```

### Rule Element
Defines context for assertions:
```xml
<sch:rule context="Invoice/LineItem">
  <!-- assertions apply to each LineItem -->
</sch:rule>
```

### Assert Element
Tests a condition (failure = error):
```xml
<sch:assert test="Quantity > 0" role="error" id="qty-positive">
  Quantity must be positive. Found: <sch:value-of select="Quantity"/>
</sch:assert>
```

### Report Element
Tests a condition (success = message):
```xml
<sch:report test="Total > 10000" role="warning">
  High-value invoice detected: <sch:value-of select="Total"/>
</sch:report>
```

## XPath Expressions

### Basic Comparisons
```xml
<!-- Equality -->
<sch:assert test="Status = 'active'">Status must be active</sch:assert>

<!-- Numeric comparisons (escape < and >) -->
<sch:assert test="Price &gt; 0">Price must be positive</sch:assert>
<sch:assert test="Quantity &lt;= MaxQuantity">Quantity exceeds maximum</sch:assert>

<!-- Not equal -->
<sch:assert test="Status != 'deleted'">Status cannot be deleted</sch:assert>
```

### Existence Checks
```xml
<!-- Element exists -->
<sch:assert test="CustomerName">Customer name is required</sch:assert>

<!-- Element has value -->
<sch:assert test="normalize-space(CustomerName)">Customer name cannot be empty</sch:assert>

<!-- Attribute exists -->
<sch:assert test="@currency">Currency attribute is required</sch:assert>
```

### Logical Operators
```xml
<!-- AND -->
<sch:assert test="StartDate and EndDate">Both dates required</sch:assert>

<!-- OR -->
<sch:assert test="Email or Phone">Contact info required</sch:assert>

<!-- NOT -->
<sch:assert test="not(Status = 'cancelled')">Invoice is cancelled</sch:assert>
```

### Conditional Logic
```xml
<!-- if-then using implication -->
<sch:assert test="not(PaymentMethod = 'Credit') or CardNumber">
  Credit payments require card number
</sch:assert>

<!-- Using if expression (XPath 2.0+) -->
<sch:assert test="if (Country = 'US') then State else true()">
  US addresses require state
</sch:assert>
```

### String Functions
```xml
<!-- Contains -->
<sch:assert test="contains(Email, '@')">Invalid email format</sch:assert>

<!-- Starts/ends with -->
<sch:assert test="starts-with(Phone, '+')">Phone must start with +</sch:assert>
<sch:assert test="ends-with(File, '.xml')">File must be XML</sch:assert>

<!-- String length -->
<sch:assert test="string-length(PostalCode) = 5">Postal code must be 5 digits</sch:assert>

<!-- Matches (XPath 2.0+ regex) -->
<sch:assert test="matches(Email, '[^@]+@[^@]+\.[^@]+')">Invalid email</sch:assert>
```

### Numeric Functions
```xml
<!-- Sum -->
<sch:assert test="sum(LineItem/Amount) = Total">
  Line items must sum to total
</sch:assert>

<!-- Count -->
<sch:assert test="count(LineItem) >= 1">At least one line item required</sch:assert>

<!-- Round/floor/ceiling -->
<sch:assert test="round(Percentage) = Percentage">Must be whole number</sch:assert>

<!-- Absolute value (XPath 2.0+) -->
<sch:assert test="abs(Subtotal - sum(LineItem/Amount)) &lt; 0.01">
  Subtotal calculation error
</sch:assert>
```

### Date Functions (XPath 2.0+)
```xml
<!-- Current date comparison -->
<sch:assert test="xs:date(ExpiryDate) &gt; current-date()">
  Document has expired
</sch:assert>

<!-- Date arithmetic -->
<sch:assert test="xs:date(DueDate) &lt;= xs:date(InvoiceDate) + xs:dayTimeDuration('P30D')">
  Due date must be within 30 days of invoice date
</sch:assert>
```

### Navigation
```xml
<!-- Parent -->
<sch:rule context="LineItem">
  <sch:assert test="../Currency">Parent must have currency</sch:assert>
</sch:rule>

<!-- Ancestors -->
<sch:assert test="ancestor::Order/@status = 'approved'">
  Order must be approved
</sch:assert>

<!-- Following siblings -->
<sch:assert test="not(following-sibling::*[name() = name(current())])">
  Element must be unique among siblings
</sch:assert>
```

## Common Validation Patterns

### Required Fields
```xml
<sch:pattern id="required-fields">
  <sch:rule context="Invoice">
    <sch:assert test="InvoiceNumber">Invoice number required</sch:assert>
    <sch:assert test="InvoiceDate">Invoice date required</sch:assert>
    <sch:assert test="Supplier">Supplier required</sch:assert>
  </sch:rule>
</sch:pattern>
```

### Conditional Required Fields
```xml
<sch:pattern id="conditional-required">
  <sch:rule context="Invoice">
    <!-- If type is credit, reason is required -->
    <sch:assert test="not(Type = 'credit') or CreditReason">
      Credit invoices require a reason
    </sch:assert>

    <!-- If international, country code required -->
    <sch:assert test="not(International = 'true') or CountryCode">
      International invoices require country code
    </sch:assert>
  </sch:rule>
</sch:pattern>
```

### Cross-Field Validation
```xml
<sch:pattern id="cross-field">
  <sch:rule context="DateRange">
    <sch:assert test="xs:date(EndDate) &gt;= xs:date(StartDate)">
      End date must be after start date
    </sch:assert>
  </sch:rule>

  <sch:rule context="PriceRange">
    <sch:assert test="number(MaxPrice) &gt;= number(MinPrice)">
      Max price must exceed min price
    </sch:assert>
  </sch:rule>
</sch:pattern>
```

### Calculation Validation
```xml
<sch:pattern id="calculations">
  <sch:rule context="Invoice">
    <!-- Line item sum -->
    <sch:assert test="abs(sum(LineItem/Amount) - Subtotal) &lt; 0.01">
      Subtotal must equal sum of line items
    </sch:assert>

    <!-- Tax calculation -->
    <sch:assert test="abs(Subtotal * TaxRate div 100 - TaxAmount) &lt; 0.01">
      Tax amount calculation error
    </sch:assert>

    <!-- Grand total -->
    <sch:assert test="abs(Subtotal + TaxAmount - GrandTotal) &lt; 0.01">
      Grand total must equal subtotal + tax
    </sch:assert>
  </sch:rule>
</sch:pattern>
```

### Uniqueness
```xml
<sch:pattern id="uniqueness">
  <sch:rule context="Invoice">
    <!-- Unique line item numbers -->
    <sch:assert test="count(LineItem/LineNumber) = count(distinct-values(LineItem/LineNumber))">
      Line item numbers must be unique
    </sch:assert>
  </sch:rule>

  <sch:rule context="LineItem">
    <!-- Unique within siblings -->
    <sch:assert test="not(preceding-sibling::LineItem[ProductCode = current()/ProductCode])">
      Product code already exists in this invoice
    </sch:assert>
  </sch:rule>
</sch:pattern>
```

### Code List Validation
```xml
<sch:pattern id="code-lists">
  <sch:rule context="Currency">
    <sch:assert test=". = ('USD', 'EUR', 'GBP', 'JPY', 'CHF')">
      Invalid currency code: <sch:value-of select="."/>
    </sch:assert>
  </sch:rule>

  <sch:rule context="CountryCode">
    <sch:assert test="string-length(.) = 2 and matches(., '[A-Z]{2}')">
      Country code must be 2 uppercase letters
    </sch:assert>
  </sch:rule>
</sch:pattern>
```

### Format Validation
```xml
<sch:pattern id="formats">
  <sch:rule context="Email">
    <sch:assert test="matches(., '[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}')">
      Invalid email format
    </sch:assert>
  </sch:rule>

  <sch:rule context="Phone">
    <sch:assert test="matches(., '^\+?[0-9\-\s\(\)]{7,20}$')">
      Invalid phone format
    </sch:assert>
  </sch:rule>

  <sch:rule context="IBAN">
    <sch:assert test="matches(., '^[A-Z]{2}[0-9]{2}[A-Z0-9]{4}[0-9]{7}([A-Z0-9]?){0,16}$')">
      Invalid IBAN format
    </sch:assert>
  </sch:rule>
</sch:pattern>
```

## Advanced Features

### Phases
Group patterns for staged validation:
```xml
<sch:phase id="structure">
  <sch:active pattern="required-fields"/>
  <sch:active pattern="data-types"/>
</sch:phase>

<sch:phase id="business">
  <sch:active pattern="calculations"/>
  <sch:active pattern="cross-field"/>
</sch:phase>

<sch:phase id="all">
  <sch:active pattern="required-fields"/>
  <sch:active pattern="data-types"/>
  <sch:active pattern="calculations"/>
  <sch:active pattern="cross-field"/>
</sch:phase>
```

### Abstract Patterns
Reusable pattern templates:
```xml
<sch:pattern abstract="true" id="date-range-check">
  <sch:rule context="$context">
    <sch:assert test="xs:date($end) &gt;= xs:date($start)">
      $message
    </sch:assert>
  </sch:rule>
</sch:pattern>

<sch:pattern is-a="date-range-check" id="invoice-dates">
  <sch:param name="context" value="Invoice"/>
  <sch:param name="start" value="InvoiceDate"/>
  <sch:param name="end" value="DueDate"/>
  <sch:param name="message" value="Due date must be after invoice date"/>
</sch:pattern>
```

### Variables (let)
```xml
<sch:rule context="Invoice">
  <sch:let name="lineTotal" value="sum(LineItem/Amount)"/>
  <sch:let name="taxAmount" value="$lineTotal * TaxRate div 100"/>

  <sch:assert test="abs($lineTotal - Subtotal) &lt; 0.01">
    Subtotal mismatch: expected <sch:value-of select="$lineTotal"/>
  </sch:assert>
</sch:rule>
```

### External Code Lists
```xml
<sch:let name="countryCodes" value="document('country-codes.xml')//Code"/>

<sch:rule context="CountryCode">
  <sch:assert test=". = $countryCodes">
    Unknown country code: <sch:value-of select="."/>
  </sch:assert>
</sch:rule>
```

### Diagnostics
```xml
<sch:pattern id="invoice-validation">
  <sch:rule context="Invoice">
    <sch:assert test="InvoiceNumber" diagnostics="missing-invoice-number">
      Invoice number is required
    </sch:assert>
  </sch:rule>
</sch:pattern>

<sch:diagnostics>
  <sch:diagnostic id="missing-invoice-number">
    The Invoice element at <sch:value-of select="name()"/>
    (position <sch:value-of select="position()"/>)
    is missing the required InvoiceNumber child element.
    Context: <sch:value-of select="ancestor::*[1]/name()"/>
  </sch:diagnostic>
</sch:diagnostics>
```

### Properties
Rich error information:
```xml
<sch:assert test="..." properties="location severity">
  Error message
</sch:assert>

<sch:properties>
  <sch:property id="location">
    <sch:value-of select="base-uri()"/>:<sch:value-of select="saxon:line-number()"/>
  </sch:property>
  <sch:property id="severity">error</sch:property>
</sch:properties>
```

## SVRL Output

Schematron Validation Report Language (SVRL) is the standard output format:

```xml
<svrl:schematron-output>
  <svrl:fired-rule context="Invoice"/>

  <svrl:failed-assert test="InvoiceNumber" location="/Invoice[1]">
    <svrl:text>Invoice number is required</svrl:text>
  </svrl:failed-assert>

  <svrl:successful-report test="Total > 10000" location="/Invoice[1]">
    <svrl:text>High-value invoice detected</svrl:text>
  </svrl:successful-report>
</svrl:schematron-output>
```

## Common Namespace Prefixes

```xml
<sch:schema xmlns:sch="http://purl.oclc.org/dsdl/schematron"
            xmlns:xs="http://www.w3.org/2001/XMLSchema"
            xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
```

| Prefix | Namespace | Purpose |
|--------|-----------|---------|
| `sch` | http://purl.oclc.org/dsdl/schematron | Schematron elements |
| `xs` | http://www.w3.org/2001/XMLSchema | XSD types in XPath |
| `xsl` | http://www.w3.org/1999/XSL/Transform | XSLT functions |

## Validation Tools

### Command Line
```bash
# Using xmllint (limited support)
xmllint --schematron rules.sch document.xml

# Using Saxon
java -jar saxon.jar -xsl:iso_svrl_for_xslt2.xsl -s:rules.sch -o:rules.xsl
java -jar saxon.jar -xsl:rules.xsl -s:document.xml

# Using ph-schematron (Java)
java -jar ph-schematron-pure.jar -s rules.sch document.xml
```

### Java Libraries
- **ph-schematron**: Most popular Java implementation
- **Probatron**: Alternative Java validator
- **SchXslt**: Modern XSLT-based implementation
