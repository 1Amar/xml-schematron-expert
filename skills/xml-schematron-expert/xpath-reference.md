# XPath Reference Guide

## XPath Basics

XPath is a query language for selecting nodes and computing values from XML documents.

## Node Selection

### Basic Axes
```xpath
/           Root node
//          Descendant (any depth)
.           Current node
..          Parent node
@           Attribute
*           Any element
@*          Any attribute
node()      Any node (element, text, comment, etc.)
text()      Text nodes only
```

### Path Examples
```xpath
/Invoice                       <!-- Root element Invoice -->
/Invoice/LineItem              <!-- Direct child LineItem -->
//LineItem                     <!-- All LineItem anywhere -->
//LineItem/Description         <!-- Description under any LineItem -->
/Invoice/@currency             <!-- currency attribute of Invoice -->
//LineItem[@id]                <!-- LineItem with id attribute -->
//LineItem[@id='123']          <!-- LineItem where id='123' -->
```

### Axes (Navigation Directions)
```xpath
child::LineItem                <!-- Same as LineItem -->
parent::Invoice                <!-- Parent Invoice element -->
ancestor::Order                <!-- Any ancestor named Order -->
ancestor-or-self::*            <!-- Current + all ancestors -->
descendant::Item               <!-- All descendant Items -->
descendant-or-self::node()     <!-- Same as // -->
following-sibling::*           <!-- Following siblings -->
preceding-sibling::*           <!-- Preceding siblings -->
following::*                   <!-- All following nodes -->
preceding::*                   <!-- All preceding nodes -->
self::Invoice                  <!-- Current if named Invoice -->
attribute::id                  <!-- Same as @id -->
```

## Predicates (Filters)

### Position Predicates
```xpath
//Item[1]                      <!-- First Item -->
//Item[last()]                 <!-- Last Item -->
//Item[last()-1]               <!-- Second to last -->
//Item[position() <= 3]        <!-- First three -->
//Item[position() mod 2 = 0]   <!-- Even positions -->
```

### Attribute Predicates
```xpath
//Item[@id]                    <!-- Has id attribute -->
//Item[not(@id)]               <!-- No id attribute -->
//Item[@id='123']              <!-- id equals '123' -->
//Item[@id!='123']             <!-- id not equals '123' -->
//Item[@price > 100]           <!-- price > 100 -->
//Item[@type='book'][@price<50] <!-- Multiple conditions (AND) -->
```

### Element Content Predicates
```xpath
//Item[Description]            <!-- Has Description child -->
//Item[not(Description)]       <!-- No Description child -->
//Item[Description='Widget']   <!-- Description equals 'Widget' -->
//Item[Price > 100]            <!-- Price element > 100 -->
//Item[starts-with(Code,'PRD')] <!-- Code starts with 'PRD' -->
//Item[contains(Name,'Special')] <!-- Name contains 'Special' -->
```

### Combined Predicates
```xpath
//Item[@active='true'][Price > 100]     <!-- AND (both) -->
//Item[@active='true' and Price > 100]  <!-- Same as above -->
//Item[@type='A' or @type='B']          <!-- OR -->
//Item[not(@deprecated)]                <!-- NOT -->
```

## Operators

### Comparison
| Operator | Description | Example |
|----------|-------------|---------|
| `=` | Equal | `@id = '123'` |
| `!=` | Not equal | `@status != 'deleted'` |
| `<` | Less than | `Price < 100` (use `&lt;` in XML) |
| `<=` | Less or equal | `Price <= 100` |
| `>` | Greater than | `Price > 100` (use `&gt;` in XML) |
| `>=` | Greater or equal | `Price >= 100` |

### Arithmetic
| Operator | Description | Example |
|----------|-------------|---------|
| `+` | Addition | `Price + Tax` |
| `-` | Subtraction | `Total - Discount` |
| `*` | Multiplication | `Quantity * Price` |
| `div` | Division | `Total div Count` |
| `mod` | Modulo | `position() mod 2` |

### Logical
| Operator | Description | Example |
|----------|-------------|---------|
| `and` | Logical AND | `@a and @b` |
| `or` | Logical OR | `@a or @b` |
| `not()` | Logical NOT | `not(@deleted)` |

### Union
```xpath
//Invoice | //CreditNote        <!-- Both Invoice and CreditNote -->
@id | @code                     <!-- id or code attribute -->
```

## Functions by Category

### String Functions

```xpath
<!-- Basic -->
string(123)                    <!-- "123" -->
concat('a', 'b', 'c')          <!-- "abc" -->
string-length('hello')         <!-- 5 -->
normalize-space('  a  b  ')    <!-- "a b" -->

<!-- Substrings -->
substring('hello', 2)          <!-- "ello" -->
substring('hello', 2, 3)       <!-- "ell" -->
substring-before('a-b', '-')   <!-- "a" -->
substring-after('a-b', '-')    <!-- "b" -->

<!-- Search -->
contains('hello', 'ell')       <!-- true -->
starts-with('hello', 'he')     <!-- true -->
ends-with('hello', 'lo')       <!-- true (2.0+) -->

<!-- Transform -->
translate('abc', 'abc', 'ABC') <!-- "ABC" -->
upper-case('hello')            <!-- "HELLO" (2.0+) -->
lower-case('HELLO')            <!-- "hello" (2.0+) -->
replace('aaa', 'a', 'b')       <!-- "bbb" (2.0+) -->

<!-- Regex (2.0+) -->
matches('hello', '^h.*o$')     <!-- true -->
replace('hello', '[aeiou]', '*') <!-- "h*ll*" -->
tokenize('a,b,c', ',')         <!-- ('a', 'b', 'c') -->
```

### Numeric Functions

```xpath
<!-- Basic -->
number('123.45')               <!-- 123.45 -->
round(3.7)                     <!-- 4 -->
floor(3.7)                     <!-- 3 -->
ceiling(3.2)                   <!-- 4 -->
abs(-5)                        <!-- 5 (2.0+) -->

<!-- Aggregation -->
sum(//Price)                   <!-- Sum of all Price values -->
count(//Item)                  <!-- Count of Item elements -->
avg(//Price)                   <!-- Average (2.0+) -->
min(//Price)                   <!-- Minimum (2.0+) -->
max(//Price)                   <!-- Maximum (2.0+) -->

<!-- Formatting -->
format-number(1234.5, '#,##0.00')  <!-- "1,234.50" -->
format-number(0.15, '0%')          <!-- "15%" -->
```

### Boolean Functions

```xpath
boolean(1)                     <!-- true -->
boolean(0)                     <!-- false -->
boolean('')                    <!-- false -->
boolean('text')                <!-- true -->
true()                         <!-- true -->
false()                        <!-- false -->
not(false())                   <!-- true -->
```

### Node Functions

```xpath
<!-- Names -->
name()                         <!-- "inv:Invoice" (with prefix) -->
local-name()                   <!-- "Invoice" (without prefix) -->
namespace-uri()                <!-- "http://example.com/invoice" -->

<!-- Position -->
position()                     <!-- Current position (1-based) -->
last()                         <!-- Size of context -->

<!-- Identity -->
generate-id()                  <!-- Unique ID for node -->
generate-id(//Invoice[1])      <!-- ID for specific node -->

<!-- Document -->
document('other.xml')          <!-- Load external document -->
doc('other.xml')               <!-- Same (2.0+) -->
```

### Sequence Functions (XPath 2.0+)

```xpath
<!-- Creation -->
(1, 2, 3)                      <!-- Sequence of integers -->
1 to 10                        <!-- 1, 2, 3, ..., 10 -->
('a', 'b', 'c')                <!-- Sequence of strings -->

<!-- Access -->
(1, 2, 3)[2]                   <!-- 2 -->
subsequence((1,2,3,4), 2, 2)   <!-- (2, 3) -->
head((1, 2, 3))                <!-- 1 (3.0+) -->
tail((1, 2, 3))                <!-- (2, 3) (3.0+) -->

<!-- Operations -->
reverse((1, 2, 3))             <!-- (3, 2, 1) -->
distinct-values((1, 2, 2, 3))  <!-- (1, 2, 3) -->
string-join(('a','b'), '-')    <!-- "a-b" -->
empty(())                      <!-- true -->
exists((1, 2))                 <!-- true -->
count((1, 2, 3))               <!-- 3 -->

<!-- Set operations -->
$a intersect $b                <!-- Common items -->
$a union $b                    <!-- All items -->
$a except $b                   <!-- Items in $a not in $b -->
```

### Date/Time Functions (XPath 2.0+)

```xpath
<!-- Current -->
current-date()                 <!-- 2024-01-15 -->
current-time()                 <!-- 10:30:00 -->
current-dateTime()             <!-- 2024-01-15T10:30:00 -->

<!-- Construction -->
xs:date('2024-01-15')
xs:time('10:30:00')
xs:dateTime('2024-01-15T10:30:00')

<!-- Components -->
year-from-date(xs:date('2024-01-15'))       <!-- 2024 -->
month-from-date(xs:date('2024-01-15'))      <!-- 1 -->
day-from-date(xs:date('2024-01-15'))        <!-- 15 -->
hours-from-time(xs:time('10:30:00'))        <!-- 10 -->
minutes-from-time(xs:time('10:30:00'))      <!-- 30 -->

<!-- Formatting -->
format-date(xs:date('2024-01-15'), '[D01]/[M01]/[Y0001]')  <!-- "15/01/2024" -->
format-dateTime($dt, '[H01]:[m01]')                        <!-- "10:30" -->

<!-- Arithmetic -->
xs:date('2024-01-15') + xs:dayTimeDuration('P30D')        <!-- 30 days later -->
xs:date('2024-02-01') - xs:date('2024-01-01')             <!-- Duration -->
```

### Conditional Functions (XPath 2.0+)

```xpath
<!-- If expression -->
if ($price > 100) then 'expensive' else 'cheap'

<!-- Type checking -->
$x instance of xs:integer
$x castable as xs:date

<!-- Empty handling -->
($value, 'default')[1]         <!-- First non-empty -->
($value, '')[1]                <!-- Value or empty string -->

<!-- Some/every (quantifiers) -->
some $x in //Price satisfies $x > 100       <!-- Any price > 100? -->
every $x in //Price satisfies $x > 0        <!-- All prices > 0? -->
```

## Common Patterns

### Find Elements by Attribute
```xpath
//*[@id='target']              <!-- Any element with id='target' -->
//input[@type='text']          <!-- Input with type='text' -->
//div[@class='active']         <!-- Div with class='active' -->
```

### Find by Text Content
```xpath
//p[text()='Hello']            <!-- p with exact text 'Hello' -->
//p[contains(text(),'Hello')]  <!-- p containing 'Hello' -->
//p[normalize-space()='Hello'] <!-- Ignoring whitespace -->
//*[text()='Hello']            <!-- Any element -->
```

### Find by Position in Parent
```xpath
//li[1]                        <!-- First li in each parent -->
//li[last()]                   <!-- Last li in each parent -->
//ul/li[1]                     <!-- First li under each ul -->
(//li)[1]                      <!-- First li in document -->
```

### Navigate Relationships
```xpath
//LineItem/..                  <!-- Parent of LineItem -->
//Invoice/following-sibling::* <!-- Siblings after Invoice -->
//Invoice/preceding-sibling::* <!-- Siblings before Invoice -->
//Invoice/ancestor::*          <!-- All ancestors -->
//Invoice/descendant::*        <!-- All descendants -->
```

### Complex Conditions
```xpath
//Item[@price > 100 and @stock > 0]           <!-- AND -->
//Item[@category='A' or @category='B']        <!-- OR -->
//Item[not(@discontinued)]                    <!-- NOT -->
//Item[@price > 100][position() <= 5]         <!-- First 5 expensive -->
//Order[LineItem[Price > 1000]]               <!-- Orders with expensive items -->
```

### Calculations
```xpath
sum(//LineItem/Price)                         <!-- Total price -->
sum(//LineItem/(Quantity * UnitPrice))        <!-- Calculated total -->
count(//Item[@status='active'])               <!-- Count actives -->
avg(//Review/Rating)                          <!-- Average rating (2.0+) -->
```

### Cross-Reference
```xpath
//Product[@id = //Order/ProductRef/@id]       <!-- Products that are ordered -->
//Order[Customer/@id = //VIP/@id]             <!-- Orders by VIP customers -->
```

## XPath in Different Contexts

### In Schematron
```xml
<sch:assert test="Price > 0">Price must be positive</sch:assert>
<sch:rule context="//Invoice[Status='active']">
```

### In XSLT
```xml
<xsl:template match="//Invoice[@type='credit']">
<xsl:value-of select="sum(LineItem/Amount)"/>
<xsl:for-each select="//Customer[Country='US']">
```

### In XSD (identity constraints)
```xml
<xs:selector xpath="inv:LineItem"/>
<xs:field xpath="@id"/>
```

### In Java (javax.xml.xpath)
```java
XPath xpath = XPathFactory.newInstance().newXPath();
String result = xpath.evaluate("//Invoice/@id", document);
NodeList nodes = (NodeList) xpath.evaluate("//Item", document, XPathConstants.NODESET);
```

## Escaping in XML

When XPath is embedded in XML attributes, escape these:
| Character | Escape |
|-----------|--------|
| `<` | `&lt;` |
| `>` | `&gt;` |
| `&` | `&amp;` |
| `"` | `&quot;` |
| `'` | `&apos;` |

Example:
```xml
<sch:assert test="Price &gt; 0 and Price &lt; 1000">
```
