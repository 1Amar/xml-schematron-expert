<?xml version="1.0" encoding="UTF-8"?>
<!-- Sample Schematron Business Rules for Invoice -->
<sch:schema xmlns:sch="http://purl.oclc.org/dsdl/schematron"
            xmlns:xs="http://www.w3.org/2001/XMLSchema"
            queryBinding="xslt2">

  <sch:title>Invoice Business Rules</sch:title>

  <!-- Namespace declaration for invoice elements -->
  <sch:ns prefix="inv" uri="http://example.com/invoice"/>

  <!-- =================================================================== -->
  <!-- Pattern: Document Level Rules                                        -->
  <!-- =================================================================== -->
  <sch:pattern id="document-rules">
    <sch:title>Document Level Validation</sch:title>

    <sch:rule context="inv:Invoice">
      <!-- BR-01: Invoice must have a number -->
      <sch:assert test="inv:InvoiceNumber" id="BR-01">
        [BR-01] Invoice must have an invoice number.
      </sch:assert>

      <!-- BR-02: Due date must be on or after issue date -->
      <sch:assert test="xs:date(inv:DueDate) >= xs:date(inv:IssueDate)" id="BR-02">
        [BR-02] Due date (<sch:value-of select="inv:DueDate"/>) must be on or after issue date (<sch:value-of select="inv:IssueDate"/>).
      </sch:assert>

      <!-- BR-03: Invoice must have at least one line item -->
      <sch:assert test="count(inv:LineItems/inv:LineItem) >= 1" id="BR-03">
        [BR-03] Invoice must have at least one line item.
      </sch:assert>

      <!-- BR-04: Seller and buyer cannot be the same -->
      <sch:assert test="inv:Seller/inv:TaxId != inv:Buyer/inv:TaxId" id="BR-04">
        [BR-04] Seller and buyer cannot have the same Tax ID.
      </sch:assert>
    </sch:rule>
  </sch:pattern>

  <!-- =================================================================== -->
  <!-- Pattern: Calculation Rules                                           -->
  <!-- =================================================================== -->
  <sch:pattern id="calculation-rules">
    <sch:title>Calculation Validation</sch:title>

    <sch:rule context="inv:LineItem">
      <!-- BR-10: Line amount = quantity * unit price -->
      <sch:let name="calculated" value="xs:decimal(inv:Quantity) * xs:decimal(inv:UnitPrice)"/>
      <sch:let name="stated" value="xs:decimal(inv:Amount)"/>
      <sch:let name="tolerance" value="0.01"/>

      <sch:assert test="abs($calculated - $stated) &lt;= $tolerance" id="BR-10">
        [BR-10] Line <sch:value-of select="@lineNumber"/>: Amount (<sch:value-of select="inv:Amount"/>)
        must equal Quantity (<sch:value-of select="inv:Quantity"/>) x UnitPrice (<sch:value-of select="inv:UnitPrice"/>)
        = <sch:value-of select="$calculated"/>.
      </sch:assert>
    </sch:rule>

    <sch:rule context="inv:Totals">
      <!-- BR-11: SubTotal = sum of line amounts -->
      <sch:let name="lineSum" value="sum(//inv:LineItem/xs:decimal(inv:Amount))"/>
      <sch:let name="subTotal" value="xs:decimal(inv:SubTotal)"/>

      <sch:assert test="abs($lineSum - $subTotal) &lt;= 0.01" id="BR-11">
        [BR-11] SubTotal (<sch:value-of select="inv:SubTotal"/>) must equal sum of line amounts (<sch:value-of select="$lineSum"/>).
      </sch:assert>

      <!-- BR-12: GrandTotal = SubTotal + TaxTotal -->
      <sch:let name="expectedGrand" value="xs:decimal(inv:SubTotal) + xs:decimal(inv:TaxTotal)"/>
      <sch:let name="statedGrand" value="xs:decimal(inv:GrandTotal)"/>

      <sch:assert test="abs($expectedGrand - $statedGrand) &lt;= 0.01" id="BR-12">
        [BR-12] GrandTotal (<sch:value-of select="inv:GrandTotal"/>) must equal SubTotal + TaxTotal
        (<sch:value-of select="inv:SubTotal"/> + <sch:value-of select="inv:TaxTotal"/> = <sch:value-of select="$expectedGrand"/>).
      </sch:assert>

      <!-- BR-13: PayableAmount = GrandTotal (unless there are adjustments) -->
      <sch:assert test="xs:decimal(inv:PayableAmount) = xs:decimal(inv:GrandTotal)" id="BR-13">
        [BR-13] PayableAmount (<sch:value-of select="inv:PayableAmount"/>) must equal GrandTotal (<sch:value-of select="inv:GrandTotal"/>).
      </sch:assert>
    </sch:rule>

    <sch:rule context="inv:TaxSummary">
      <!-- BR-14: TaxTotal = sum of tax amounts in summary -->
      <sch:let name="taxLineSum" value="sum(inv:TaxLine/xs:decimal(inv:TaxAmount))"/>
      <sch:let name="taxTotal" value="xs:decimal(//inv:Totals/inv:TaxTotal)"/>

      <sch:assert test="abs($taxLineSum - $taxTotal) &lt;= 0.01" id="BR-14">
        [BR-14] TaxTotal (<sch:value-of select="$taxTotal"/>) must equal sum of TaxLine amounts (<sch:value-of select="$taxLineSum"/>).
      </sch:assert>
    </sch:rule>

    <sch:rule context="inv:TaxLine">
      <!-- BR-15: Tax amount = taxable amount * rate -->
      <sch:let name="expectedTax" value="xs:decimal(inv:TaxableAmount) * xs:decimal(inv:TaxPercent) div 100"/>
      <sch:let name="statedTax" value="xs:decimal(inv:TaxAmount)"/>

      <sch:assert test="abs($expectedTax - $statedTax) &lt;= 0.01" id="BR-15">
        [BR-15] TaxAmount (<sch:value-of select="inv:TaxAmount"/>) must equal TaxableAmount
        (<sch:value-of select="inv:TaxableAmount"/>) x <sch:value-of select="inv:TaxPercent"/>%
        = <sch:value-of select="round($expectedTax * 100) div 100"/>.
      </sch:assert>
    </sch:rule>
  </sch:pattern>

  <!-- =================================================================== -->
  <!-- Pattern: Party Rules                                                 -->
  <!-- =================================================================== -->
  <sch:pattern id="party-rules">
    <sch:title>Party Information Validation</sch:title>

    <sch:rule context="inv:Seller">
      <!-- BR-20: Seller must have name -->
      <sch:assert test="normalize-space(inv:Name)" id="BR-20">
        [BR-20] Seller name is required.
      </sch:assert>

      <!-- BR-21: Seller must have Tax ID for B2B -->
      <sch:assert test="inv:TaxId" id="BR-21">
        [BR-21] Seller Tax ID is required.
      </sch:assert>
    </sch:rule>

    <sch:rule context="inv:Buyer">
      <!-- BR-22: Buyer must have name -->
      <sch:assert test="normalize-space(inv:Name)" id="BR-22">
        [BR-22] Buyer name is required.
      </sch:assert>
    </sch:rule>

    <sch:rule context="inv:Address">
      <!-- BR-23: Address must have city -->
      <sch:assert test="normalize-space(inv:City)" id="BR-23">
        [BR-23] City is required in address.
      </sch:assert>

      <!-- BR-24: Address must have country -->
      <sch:assert test="inv:Country" id="BR-24">
        [BR-24] Country is required in address.
      </sch:assert>
    </sch:rule>
  </sch:pattern>

  <!-- =================================================================== -->
  <!-- Pattern: Line Item Rules                                             -->
  <!-- =================================================================== -->
  <sch:pattern id="line-item-rules">
    <sch:title>Line Item Validation</sch:title>

    <sch:rule context="inv:LineItems">
      <!-- BR-30: Line numbers must be unique -->
      <sch:assert test="count(inv:LineItem/@lineNumber) = count(distinct-values(inv:LineItem/@lineNumber))" id="BR-30">
        [BR-30] Line numbers must be unique within the invoice.
      </sch:assert>
    </sch:rule>

    <sch:rule context="inv:LineItem">
      <!-- BR-31: Description is required -->
      <sch:assert test="normalize-space(inv:Description)" id="BR-31">
        [BR-31] Line <sch:value-of select="@lineNumber"/>: Description is required.
      </sch:assert>

      <!-- BR-32: Quantity must be positive -->
      <sch:assert test="xs:decimal(inv:Quantity) > 0" id="BR-32">
        [BR-32] Line <sch:value-of select="@lineNumber"/>: Quantity must be greater than zero.
      </sch:assert>

      <!-- BR-33: Unit price must be non-negative -->
      <sch:assert test="xs:decimal(inv:UnitPrice) >= 0" id="BR-33">
        [BR-33] Line <sch:value-of select="@lineNumber"/>: Unit price cannot be negative.
      </sch:assert>

      <!-- BR-34: If tax category is S, tax percent must be > 0 -->
      <sch:assert test="not(inv:TaxCategory = 'S') or xs:decimal(inv:TaxPercent) > 0" id="BR-34">
        [BR-34] Line <sch:value-of select="@lineNumber"/>: Standard rate (S) requires tax percent > 0.
      </sch:assert>

      <!-- BR-35: If tax category is Z or E, tax percent must be 0 -->
      <sch:assert test="not(inv:TaxCategory = ('Z', 'E')) or xs:decimal(inv:TaxPercent) = 0" id="BR-35">
        [BR-35] Line <sch:value-of select="@lineNumber"/>: Zero-rated (Z) or Exempt (E) must have 0% tax.
      </sch:assert>
    </sch:rule>
  </sch:pattern>

  <!-- =================================================================== -->
  <!-- Pattern: Payment Rules                                               -->
  <!-- =================================================================== -->
  <sch:pattern id="payment-rules">
    <sch:title>Payment Information Validation</sch:title>

    <sch:rule context="inv:PaymentTerms">
      <!-- BR-40: Bank account required for bank transfer -->
      <sch:assert test="not(inv:PaymentMethod = 'BankTransfer') or inv:BankAccount" id="BR-40">
        [BR-40] Bank account details required for bank transfer payment method.
      </sch:assert>
    </sch:rule>

    <sch:rule context="inv:BankAccount">
      <!-- BR-41: IBAN is required -->
      <sch:assert test="inv:IBAN" id="BR-41">
        [BR-41] IBAN is required in bank account details.
      </sch:assert>
    </sch:rule>
  </sch:pattern>

  <!-- =================================================================== -->
  <!-- Pattern: Warnings (reports, not errors)                              -->
  <!-- =================================================================== -->
  <sch:pattern id="warnings">
    <sch:title>Business Warnings</sch:title>

    <sch:rule context="inv:Invoice">
      <!-- WARN-01: High value invoice -->
      <sch:report test="xs:decimal(inv:Totals/inv:GrandTotal) > 10000" id="WARN-01">
        [WARN-01] High value invoice: <sch:value-of select="inv:Totals/inv:GrandTotal"/> <sch:value-of select="inv:Currency"/>.
      </sch:report>

      <!-- WARN-02: Long payment terms -->
      <sch:report test="xs:date(inv:DueDate) - xs:date(inv:IssueDate) > xs:dayTimeDuration('P60D')" id="WARN-02">
        [WARN-02] Payment terms exceed 60 days.
      </sch:report>
    </sch:rule>

    <sch:rule context="inv:Buyer">
      <!-- WARN-03: Buyer without Tax ID -->
      <sch:report test="not(inv:TaxId)" id="WARN-03">
        [WARN-03] Buyer has no Tax ID - verify if this is a B2C transaction.
      </sch:report>
    </sch:rule>
  </sch:pattern>

</sch:schema>
