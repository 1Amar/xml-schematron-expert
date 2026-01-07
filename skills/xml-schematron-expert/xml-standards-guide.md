# XML Standards Guide

## E-Invoicing Standards Overview

### Standard Hierarchy
```
                    UN/CEFACT CII
                         |
              +----------+----------+
              |                     |
            UBL 2.1              Cross-Industry Invoice
              |
    +---------+---------+
    |         |         |
  PEPPOL    Factur-X   ZUGFeRD
   BIS       (FR)       (DE)
```

## UBL (Universal Business Language)

### What is UBL?
OASIS standard for business documents (invoices, orders, etc.). Version 2.1 is most widely used.

### Common UBL Document Types
| Document | Root Element | Purpose |
|----------|--------------|---------|
| Invoice | `Invoice` | Standard invoice |
| CreditNote | `CreditNote` | Credit memo |
| Order | `Order` | Purchase order |
| OrderResponse | `OrderResponse` | Order acknowledgment |
| DespatchAdvice | `DespatchAdvice` | Shipping notice |
| Catalogue | `Catalogue` | Product catalog |

### UBL Namespaces
```xml
<!-- UBL 2.1 Invoice -->
<Invoice xmlns="urn:oasis:names:specification:ubl:schema:xsd:Invoice-2"
         xmlns:cac="urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2"
         xmlns:cbc="urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2">
```

| Prefix | Namespace | Content |
|--------|-----------|---------|
| (default) | urn:oasis:names:specification:ubl:schema:xsd:Invoice-2 | Document root |
| `cac` | CommonAggregateComponents-2 | Complex structures |
| `cbc` | CommonBasicComponents-2 | Simple elements |
| `ext` | CommonExtensionComponents-2 | Extensions |

### UBL Invoice Structure
```xml
<Invoice xmlns="urn:oasis:names:specification:ubl:schema:xsd:Invoice-2"
         xmlns:cac="urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2"
         xmlns:cbc="urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2">

  <!-- Header -->
  <cbc:UBLVersionID>2.1</cbc:UBLVersionID>
  <cbc:CustomizationID>urn:cen.eu:en16931:2017</cbc:CustomizationID>
  <cbc:ProfileID>urn:fdc:peppol.eu:2017:poacc:billing:01:1.0</cbc:ProfileID>
  <cbc:ID>INV-2024-001</cbc:ID>
  <cbc:IssueDate>2024-01-15</cbc:IssueDate>
  <cbc:InvoiceTypeCode>380</cbc:InvoiceTypeCode>
  <cbc:DocumentCurrencyCode>EUR</cbc:DocumentCurrencyCode>

  <!-- Seller -->
  <cac:AccountingSupplierParty>
    <cac:Party>
      <cac:PartyName>
        <cbc:Name>Seller Company</cbc:Name>
      </cac:PartyName>
      <cac:PostalAddress>
        <cbc:StreetName>Main Street 1</cbc:StreetName>
        <cbc:CityName>Amsterdam</cbc:CityName>
        <cbc:PostalZone>1000AA</cbc:PostalZone>
        <cac:Country>
          <cbc:IdentificationCode>NL</cbc:IdentificationCode>
        </cac:Country>
      </cac:PostalAddress>
      <cac:PartyTaxScheme>
        <cbc:CompanyID>NL123456789B01</cbc:CompanyID>
        <cac:TaxScheme>
          <cbc:ID>VAT</cbc:ID>
        </cac:TaxScheme>
      </cac:PartyTaxScheme>
    </cac:Party>
  </cac:AccountingSupplierParty>

  <!-- Buyer -->
  <cac:AccountingCustomerParty>
    <cac:Party>
      <cac:PartyName>
        <cbc:Name>Buyer Company</cbc:Name>
      </cac:PartyName>
      <!-- Similar structure -->
    </cac:Party>
  </cac:AccountingCustomerParty>

  <!-- Tax Summary -->
  <cac:TaxTotal>
    <cbc:TaxAmount currencyID="EUR">21.00</cbc:TaxAmount>
    <cac:TaxSubtotal>
      <cbc:TaxableAmount currencyID="EUR">100.00</cbc:TaxableAmount>
      <cbc:TaxAmount currencyID="EUR">21.00</cbc:TaxAmount>
      <cac:TaxCategory>
        <cbc:ID>S</cbc:ID>
        <cbc:Percent>21</cbc:Percent>
        <cac:TaxScheme>
          <cbc:ID>VAT</cbc:ID>
        </cac:TaxScheme>
      </cac:TaxCategory>
    </cac:TaxSubtotal>
  </cac:TaxTotal>

  <!-- Totals -->
  <cac:LegalMonetaryTotal>
    <cbc:LineExtensionAmount currencyID="EUR">100.00</cbc:LineExtensionAmount>
    <cbc:TaxExclusiveAmount currencyID="EUR">100.00</cbc:TaxExclusiveAmount>
    <cbc:TaxInclusiveAmount currencyID="EUR">121.00</cbc:TaxInclusiveAmount>
    <cbc:PayableAmount currencyID="EUR">121.00</cbc:PayableAmount>
  </cac:LegalMonetaryTotal>

  <!-- Line Items -->
  <cac:InvoiceLine>
    <cbc:ID>1</cbc:ID>
    <cbc:InvoicedQuantity unitCode="C62">1</cbc:InvoicedQuantity>
    <cbc:LineExtensionAmount currencyID="EUR">100.00</cbc:LineExtensionAmount>
    <cac:Item>
      <cbc:Description>Professional Services</cbc:Description>
      <cbc:Name>Consulting</cbc:Name>
      <cac:ClassifiedTaxCategory>
        <cbc:ID>S</cbc:ID>
        <cbc:Percent>21</cbc:Percent>
        <cac:TaxScheme>
          <cbc:ID>VAT</cbc:ID>
        </cac:TaxScheme>
      </cac:ClassifiedTaxCategory>
    </cac:Item>
    <cac:Price>
      <cbc:PriceAmount currencyID="EUR">100.00</cbc:PriceAmount>
    </cac:Price>
  </cac:InvoiceLine>

</Invoice>
```

## PEPPOL BIS (Business Interoperability Specifications)

### What is PEPPOL?
Pan-European Public Procurement Online - network for cross-border e-procurement and e-invoicing.

### PEPPOL BIS Billing 3.0
Built on UBL 2.1, adds business rules via Schematron.

### Key PEPPOL Identifiers
```xml
<!-- Customization ID (specifies PEPPOL BIS version) -->
<cbc:CustomizationID>urn:cen.eu:en16931:2017#compliant#urn:fdc:peppol.eu:2017:poacc:billing:3.0</cbc:CustomizationID>

<!-- Profile ID (business process) -->
<cbc:ProfileID>urn:fdc:peppol.eu:2017:poacc:billing:01:1.0</cbc:ProfileID>
```

### PEPPOL Participant IDs
```xml
<!-- Endpoint ID (PEPPOL address) -->
<cbc:EndpointID schemeID="0088">1234567890123</cbc:EndpointID>  <!-- GLN -->
<cbc:EndpointID schemeID="0184">NL123456789</cbc:EndpointID>    <!-- PEPPOL ID -->
<cbc:EndpointID schemeID="9925">BE0123456789</cbc:EndpointID>   <!-- Belgian KBO -->
```

### Common PEPPOL Scheme IDs
| Scheme ID | Description | Example |
|-----------|-------------|---------|
| 0088 | GLN (Global Location Number) | 1234567890123 |
| 0184 | PEPPOL Participant ID | NL:KVK:12345678 |
| 0106 | Dutch KvK number | 12345678 |
| 9925 | Belgian enterprise number | 0123456789 |
| 0007 | Swedish org number | 1234567890 |

### PEPPOL Validation
Three-layer validation:
1. **XSD**: UBL 2.1 schema
2. **EN16931 Schematron**: European norm rules
3. **PEPPOL Schematron**: PEPPOL-specific rules

```bash
# Validate PEPPOL invoice
java -jar ph-schematron.jar -s peppol-bis-billing-3.sch invoice.xml
```

## EN 16931 (European E-Invoice Standard)

### What is EN 16931?
European standard for electronic invoicing, mandated for B2G invoices in EU.

### Core Elements
| ID | Element | Cardinality |
|----|---------|-------------|
| BT-1 | Invoice number | 1..1 |
| BT-2 | Invoice issue date | 1..1 |
| BT-3 | Invoice type code | 1..1 |
| BT-5 | Invoice currency code | 1..1 |
| BT-27 | Seller name | 1..1 |
| BT-31 | Seller VAT identifier | 0..1 |
| BT-44 | Buyer name | 1..1 |

### EN 16931 Syntax Bindings
- **UBL 2.1** (most common)
- **UN/CEFACT CII D16B**

## UN/CEFACT CII (Cross-Industry Invoice)

### CII Structure
```xml
<rsm:CrossIndustryInvoice
    xmlns:rsm="urn:un:unece:uncefact:data:standard:CrossIndustryInvoice:100"
    xmlns:ram="urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100"
    xmlns:udt="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100">

  <rsm:ExchangedDocumentContext>
    <ram:GuidelineSpecifiedDocumentContextParameter>
      <ram:ID>urn:cen.eu:en16931:2017</ram:ID>
    </ram:GuidelineSpecifiedDocumentContextParameter>
  </rsm:ExchangedDocumentContext>

  <rsm:ExchangedDocument>
    <ram:ID>INV-001</ram:ID>
    <ram:TypeCode>380</ram:TypeCode>
    <ram:IssueDateTime>
      <udt:DateTimeString format="102">20240115</udt:DateTimeString>
    </ram:IssueDateTime>
  </rsm:ExchangedDocument>

  <rsm:SupplyChainTradeTransaction>
    <!-- Trade parties, delivery, settlement -->
  </rsm:SupplyChainTradeTransaction>

</rsm:CrossIndustryInvoice>
```

## ZUGFeRD / Factur-X

### What is ZUGFeRD/Factur-X?
Hybrid format: PDF/A-3 with embedded XML invoice data.

### Profiles
| Profile | Description | Use Case |
|---------|-------------|----------|
| MINIMUM | Basic header data | Archive only |
| BASIC WL | Without line items | Simple invoices |
| BASIC | With line items | Standard invoices |
| EN16931 | Full EN 16931 | Cross-border B2G |
| EXTENDED | Extra data | Complex B2B |

### ZUGFeRD XML (CII-based)
```xml
<rsm:CrossIndustryInvoice>
  <rsm:ExchangedDocumentContext>
    <ram:GuidelineSpecifiedDocumentContextParameter>
      <ram:ID>urn:factur-x.eu:1p0:extended</ram:ID>
    </ram:GuidelineSpecifiedDocumentContextParameter>
  </rsm:ExchangedDocumentContext>
  <!-- ... -->
</rsm:CrossIndustryInvoice>
```

## Code Lists

### Invoice Type Codes (UNTDID 1001)
| Code | Description |
|------|-------------|
| 380 | Commercial invoice |
| 381 | Credit note |
| 383 | Debit note |
| 384 | Corrected invoice |
| 389 | Self-billed invoice |
| 751 | Invoice information for accounting |

### Tax Category Codes
| Code | Description |
|------|-------------|
| S | Standard rate |
| Z | Zero rated |
| E | Exempt |
| AE | Reverse charge |
| K | Intra-community |
| G | Export |
| O | Outside scope |
| L | Canary Islands |
| M | Ceuta and Melilla |

### Unit Codes (UN/ECE Rec 20)
| Code | Description |
|------|-------------|
| C62 | One (piece) |
| HUR | Hour |
| DAY | Day |
| MON | Month |
| KGM | Kilogram |
| MTR | Metre |
| LTR | Litre |
| EA | Each |

### Currency Codes (ISO 4217)
| Code | Currency |
|------|----------|
| EUR | Euro |
| USD | US Dollar |
| GBP | British Pound |
| CHF | Swiss Franc |
| SEK | Swedish Krona |

### Country Codes (ISO 3166-1)
| Code | Country |
|------|---------|
| NL | Netherlands |
| DE | Germany |
| FR | France |
| BE | Belgium |
| GB | United Kingdom |

## XRechnung (German Standard)

### XRechnung Specifics
German CIUS (Core Invoice Usage Specification) of EN 16931.

```xml
<cbc:CustomizationID>urn:cen.eu:en16931:2017#compliant#urn:xoev-de:kosit:standard:xrechnung_2.3</cbc:CustomizationID>
```

### Leitweg-ID (Routing ID)
```xml
<cbc:BuyerReference>04011000-12345-67</cbc:BuyerReference>
```

## Validation Resources

### Schema Locations
- **UBL 2.1**: http://docs.oasis-open.org/ubl/os-UBL-2.1/
- **PEPPOL**: https://docs.peppol.eu/poacc/billing/3.0/
- **EN 16931**: https://github.com/ConnectingEurope/eInvoicing-EN16931
- **XRechnung**: https://www.xoev.de/xrechnung-16702

### Validation Tools
| Tool | Supports | Platform |
|------|----------|----------|
| KoSIT Validator | XRechnung, UBL, CII | Java |
| ph-schematron | Any Schematron | Java |
| Mustang | ZUGFeRD, Factur-X | Java |
| PEPPOL Testbed | PEPPOL BIS | Web |

### Example: KoSIT Validator
```bash
java -jar validationtool.jar -s scenarios.xml -r reports/ invoice.xml
```

## Common Schematron Rules

### PEPPOL Business Rule Examples
```xml
<!-- BR-01: Invoice must have an invoice number -->
<rule context="ubl:Invoice">
  <assert test="cbc:ID">[BR-01] Invoice must have an invoice number</assert>
</rule>

<!-- BR-CO-10: Sum of line amounts = Line extension amount -->
<rule context="cac:LegalMonetaryTotal">
  <assert test="xs:decimal(cbc:LineExtensionAmount) =
                sum(//cac:InvoiceLine/xs:decimal(cbc:LineExtensionAmount))">
    [BR-CO-10] Sum of line amounts must equal total
  </assert>
</rule>

<!-- PEPPOL-EN16931-R004: Specification identifier required -->
<rule context="ubl:Invoice | ubl:CreditNote">
  <assert test="starts-with(cbc:CustomizationID, 'urn:cen.eu:en16931')">
    [PEPPOL-EN16931-R004] Specification identifier must start with EN16931
  </assert>
</rule>
```

## Testing & Validation Workflow

1. **XSD Validation**: Basic structure check
2. **EN 16931 Schematron**: European norm compliance
3. **CIUS Schematron**: Country-specific rules (PEPPOL, XRechnung)
4. **Code list validation**: Valid codes used
5. **Business validation**: Domain-specific rules

```bash
# Complete validation chain
xmllint --schema UBL-Invoice-2.1.xsd invoice.xml
java -jar ph-schematron.jar -s EN16931-UBL.sch invoice.xml
java -jar ph-schematron.jar -s PEPPOL-EN16931-UBL.sch invoice.xml
```
