# XSLT Transformation Reference

## What is XSLT?

XSLT (eXtensible Stylesheet Language Transformations) transforms XML documents into other formats: different XML, HTML, text, JSON, etc.

## Basic Structure

```xml
<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform">

  <!-- Output format -->
  <xsl:output method="xml" indent="yes"/>

  <!-- Root template -->
  <xsl:template match="/">
    <output>
      <xsl:apply-templates/>
    </output>
  </xsl:template>

  <!-- Element templates -->
  <xsl:template match="element">
    <transformed>
      <xsl:value-of select="."/>
    </transformed>
  </xsl:template>

</xsl:stylesheet>
```

## Output Methods

```xml
<!-- XML output -->
<xsl:output method="xml" indent="yes" encoding="UTF-8"/>

<!-- HTML output -->
<xsl:output method="html" indent="yes" doctype-system="about:legacy-compat"/>

<!-- Text output -->
<xsl:output method="text" encoding="UTF-8"/>

<!-- JSON-like output (XSLT 3.0) -->
<xsl:output method="json" indent="yes"/>
```

## Core Elements

### Templates

```xml
<!-- Match template (most common) -->
<xsl:template match="Invoice">
  <bill><xsl:apply-templates/></bill>
</xsl:template>

<!-- Named template (like a function) -->
<xsl:template name="formatDate">
  <xsl:param name="date"/>
  <xsl:value-of select="format-date($date, '[Y0001]-[M01]-[D01]')"/>
</xsl:template>

<!-- Call named template -->
<xsl:call-template name="formatDate">
  <xsl:with-param name="date" select="InvoiceDate"/>
</xsl:call-template>
```

### Applying Templates

```xml
<!-- Apply to all children -->
<xsl:apply-templates/>

<!-- Apply to specific elements -->
<xsl:apply-templates select="LineItem"/>

<!-- Apply with mode -->
<xsl:apply-templates select="Customer" mode="summary"/>

<!-- Template with mode -->
<xsl:template match="Customer" mode="summary">
  <xsl:value-of select="Name"/>
</xsl:template>
```

### Outputting Values

```xml
<!-- Text content -->
<xsl:value-of select="ProductName"/>

<!-- Copy element as-is -->
<xsl:copy-of select="Address"/>

<!-- Copy current element structure -->
<xsl:copy>
  <xsl:apply-templates/>
</xsl:copy>

<!-- Literal text -->
<xsl:text>Fixed text here</xsl:text>
```

### Creating Elements & Attributes

```xml
<!-- Static element -->
<newElement>content</newElement>

<!-- Dynamic element name -->
<xsl:element name="{local-name()}">
  <xsl:apply-templates/>
</xsl:element>

<!-- Static attribute -->
<element attr="value"/>

<!-- Dynamic attribute -->
<xsl:attribute name="id">
  <xsl:value-of select="@code"/>
</xsl:attribute>

<!-- Attribute value template -->
<element id="{@code}" class="{$className}"/>
```

### Conditionals

```xml
<!-- If (no else) -->
<xsl:if test="Price > 100">
  <expensive>true</expensive>
</xsl:if>

<!-- Choose/when/otherwise (if-else-if) -->
<xsl:choose>
  <xsl:when test="Status = 'active'">
    <state>Active</state>
  </xsl:when>
  <xsl:when test="Status = 'pending'">
    <state>Pending</state>
  </xsl:when>
  <xsl:otherwise>
    <state>Unknown</state>
  </xsl:otherwise>
</xsl:choose>
```

### Loops

```xml
<!-- For-each loop -->
<xsl:for-each select="LineItem">
  <item>
    <xsl:value-of select="Description"/>
  </item>
</xsl:for-each>

<!-- With sorting -->
<xsl:for-each select="LineItem">
  <xsl:sort select="Price" data-type="number" order="descending"/>
  <item><xsl:value-of select="Description"/></item>
</xsl:for-each>

<!-- For-each-group (XSLT 2.0+) -->
<xsl:for-each-group select="LineItem" group-by="Category">
  <category name="{current-grouping-key()}">
    <xsl:for-each select="current-group()">
      <item><xsl:value-of select="Description"/></item>
    </xsl:for-each>
  </category>
</xsl:for-each-group>
```

### Variables & Parameters

```xml
<!-- Variable (immutable) -->
<xsl:variable name="taxRate" select="0.21"/>
<xsl:variable name="fullName">
  <xsl:value-of select="FirstName"/>
  <xsl:text> </xsl:text>
  <xsl:value-of select="LastName"/>
</xsl:variable>

<!-- Parameter (can have default, overridable) -->
<xsl:param name="currency" select="'EUR'"/>

<!-- Stylesheet parameter (from command line) -->
<xsl:stylesheet>
  <xsl:param name="outputFormat" select="'detailed'"/>
</xsl:stylesheet>
```

## Common Transformation Patterns

### Identity Transform (Copy Everything)
```xml
<xsl:template match="@* | node()">
  <xsl:copy>
    <xsl:apply-templates select="@* | node()"/>
  </xsl:copy>
</xsl:template>
```

### Identity + Modifications
```xml
<!-- Copy everything by default -->
<xsl:template match="@* | node()">
  <xsl:copy>
    <xsl:apply-templates select="@* | node()"/>
  </xsl:copy>
</xsl:template>

<!-- But rename this element -->
<xsl:template match="OldName">
  <NewName>
    <xsl:apply-templates select="@* | node()"/>
  </NewName>
</xsl:template>

<!-- And remove this attribute -->
<xsl:template match="@obsoleteAttr"/>

<!-- And add a new element -->
<xsl:template match="Invoice">
  <xsl:copy>
    <xsl:apply-templates select="@*"/>
    <GeneratedDate><xsl:value-of select="current-date()"/></GeneratedDate>
    <xsl:apply-templates select="node()"/>
  </xsl:copy>
</xsl:template>
```

### Restructuring XML
```xml
<!-- Input: flat list -->
<items>
  <item category="A">Item 1</item>
  <item category="B">Item 2</item>
  <item category="A">Item 3</item>
</items>

<!-- Output: grouped structure -->
<xsl:template match="items">
  <categories>
    <xsl:for-each-group select="item" group-by="@category">
      <category name="{current-grouping-key()}">
        <xsl:for-each select="current-group()">
          <item><xsl:value-of select="."/></item>
        </xsl:for-each>
      </category>
    </xsl:for-each-group>
  </categories>
</xsl:template>
```

### Filtering Elements
```xml
<!-- Only process items over $100 -->
<xsl:template match="Items">
  <ExpensiveItems>
    <xsl:apply-templates select="Item[Price > 100]"/>
  </ExpensiveItems>
</xsl:template>
```

### Merging Documents
```xml
<xsl:variable name="lookup" select="document('lookup.xml')"/>

<xsl:template match="ProductCode">
  <xsl:variable name="code" select="."/>
  <ProductName>
    <xsl:value-of select="$lookup//Product[@code = $code]/Name"/>
  </ProductName>
</xsl:template>
```

### XML to HTML
```xml
<xsl:template match="Invoice">
  <html>
    <head><title>Invoice <xsl:value-of select="InvoiceNumber"/></title></head>
    <body>
      <h1>Invoice</h1>
      <table>
        <xsl:apply-templates select="LineItem"/>
      </table>
    </body>
  </html>
</xsl:template>

<xsl:template match="LineItem">
  <tr>
    <td><xsl:value-of select="Description"/></td>
    <td><xsl:value-of select="format-number(Price, '#,##0.00')"/></td>
  </tr>
</xsl:template>
```

### XML to CSV/Text
```xml
<xsl:output method="text"/>

<xsl:template match="/">
  <xsl:text>Name,Email,Phone&#10;</xsl:text>
  <xsl:apply-templates select="//Contact"/>
</xsl:template>

<xsl:template match="Contact">
  <xsl:value-of select="Name"/>
  <xsl:text>,</xsl:text>
  <xsl:value-of select="Email"/>
  <xsl:text>,</xsl:text>
  <xsl:value-of select="Phone"/>
  <xsl:text>&#10;</xsl:text>
</xsl:template>
```

## Namespace Handling

```xml
<xsl:stylesheet version="2.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:inv="http://example.com/invoice"
                xmlns:out="http://example.com/output"
                exclude-result-prefixes="inv">

  <!-- Match namespaced element -->
  <xsl:template match="inv:Invoice">
    <out:Bill>
      <xsl:apply-templates/>
    </out:Bill>
  </xsl:template>

  <!-- Change namespace -->
  <xsl:template match="inv:*">
    <xsl:element name="{local-name()}" namespace="http://example.com/output">
      <xsl:apply-templates select="@* | node()"/>
    </xsl:element>
  </xsl:template>

</xsl:stylesheet>
```

## Useful Functions

### String Functions
```xml
concat('Hello', ' ', 'World')           <!-- "Hello World" -->
substring('Hello', 1, 3)                <!-- "Hel" -->
substring-after('a-b-c', '-')           <!-- "b-c" -->
substring-before('a-b-c', '-')          <!-- "a" -->
translate('abc', 'abc', 'ABC')          <!-- "ABC" -->
normalize-space('  hello  world  ')     <!-- "hello world" -->
upper-case('hello')                     <!-- "HELLO" (2.0+) -->
lower-case('HELLO')                     <!-- "hello" (2.0+) -->
replace('hello', 'l', 'L')              <!-- "heLLo" (2.0+) -->
tokenize('a,b,c', ',')                  <!-- ('a', 'b', 'c') (2.0+) -->
string-join(('a','b','c'), '-')         <!-- "a-b-c" (2.0+) -->
```

### Number Functions
```xml
sum(//Price)                            <!-- Sum of all prices -->
count(//Item)                           <!-- Count of items -->
format-number(1234.5, '#,##0.00')       <!-- "1,234.50" -->
round(3.7)                              <!-- 4 -->
floor(3.7)                              <!-- 3 -->
ceiling(3.2)                            <!-- 4 -->
```

### Date Functions (XSLT 2.0+)
```xml
current-date()                          <!-- 2024-01-15 -->
current-dateTime()                      <!-- 2024-01-15T10:30:00 -->
format-date(xs:date('2024-01-15'), '[D01]/[M01]/[Y0001]')  <!-- "15/01/2024" -->
format-dateTime($dt, '[H01]:[m01]:[s01]')                  <!-- "10:30:00" -->
year-from-date(xs:date('2024-01-15'))   <!-- 2024 -->
```

### Node Functions
```xml
name()                                  <!-- Element name with prefix -->
local-name()                            <!-- Element name without prefix -->
namespace-uri()                         <!-- Namespace URI -->
position()                              <!-- Position in current node list -->
last()                                  <!-- Size of current node list -->
generate-id()                           <!-- Unique ID for node -->
```

## Running XSLT

### Command Line
```bash
# Saxon (most common, supports XSLT 2.0/3.0)
java -jar saxon-he.jar -s:input.xml -xsl:transform.xslt -o:output.xml

# With parameters
java -jar saxon-he.jar -s:input.xml -xsl:transform.xslt currency=USD

# xsltproc (XSLT 1.0 only)
xsltproc -o output.xml transform.xslt input.xml

# With parameters
xsltproc --param currency "'USD'" transform.xslt input.xml
```

### Java Code
```java
TransformerFactory factory = TransformerFactory.newInstance();
Transformer transformer = factory.newTransformer(
    new StreamSource(new File("transform.xslt")));
transformer.setParameter("currency", "USD");
transformer.transform(
    new StreamSource(new File("input.xml")),
    new StreamResult(new File("output.xml")));
```

## XSLT Version Differences

| Feature | XSLT 1.0 | XSLT 2.0 | XSLT 3.0 |
|---------|----------|----------|----------|
| XPath version | 1.0 | 2.0 | 3.1 |
| Grouping | Manual | for-each-group | for-each-group |
| Regular expressions | No | Yes | Yes |
| Multiple outputs | No | xsl:result-document | xsl:result-document |
| Functions | No | xsl:function | xsl:function |
| Sequences | No | Yes | Yes |
| JSON support | No | No | Yes |
| Streaming | No | No | Yes |

## Debugging Tips

1. **Use xsl:message** for debugging output:
```xml
<xsl:message>Processing: <xsl:value-of select="name()"/></xsl:message>
```

2. **Check template matching** - add identity transform to see what's not being processed

3. **Watch for namespace issues** - most common cause of "nothing matches"

4. **Use terminate="yes"** to stop on errors:
```xml
<xsl:message terminate="yes">Fatal error: missing required element</xsl:message>
```
