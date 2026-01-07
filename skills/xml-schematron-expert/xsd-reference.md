# XSD Reference Guide

## Built-in Data Types

### Primitive Types
| Type | Description | Example |
|------|-------------|---------|
| `xs:string` | Character sequence | "Hello" |
| `xs:boolean` | true or false | true, false, 1, 0 |
| `xs:decimal` | Decimal number | 3.14159 |
| `xs:float` | 32-bit floating point | 3.14E2 |
| `xs:double` | 64-bit floating point | 3.14159265359E0 |
| `xs:duration` | Time duration | P1Y2M3DT4H5M6S |
| `xs:dateTime` | Date and time | 2024-01-15T10:30:00Z |
| `xs:time` | Time of day | 10:30:00 |
| `xs:date` | Calendar date | 2024-01-15 |
| `xs:gYearMonth` | Year and month | 2024-01 |
| `xs:gYear` | Year | 2024 |
| `xs:gMonthDay` | Month and day | --01-15 |
| `xs:gDay` | Day of month | ---15 |
| `xs:gMonth` | Month | --01 |
| `xs:hexBinary` | Hex-encoded binary | 48656C6C6F |
| `xs:base64Binary` | Base64-encoded binary | SGVsbG8= |
| `xs:anyURI` | URI reference | https://example.com |
| `xs:QName` | Qualified name | xs:string |
| `xs:NOTATION` | Notation reference | (rarely used) |

### Derived Types
| Type | Base | Description |
|------|------|-------------|
| `xs:normalizedString` | string | No line feeds, tabs, CR |
| `xs:token` | normalizedString | No leading/trailing/multiple spaces |
| `xs:language` | token | Language tag (e.g., en-US) |
| `xs:NMTOKEN` | token | XML name token |
| `xs:Name` | token | XML name |
| `xs:NCName` | Name | Non-colonized name |
| `xs:ID` | NCName | Unique identifier |
| `xs:IDREF` | NCName | Reference to ID |
| `xs:ENTITY` | NCName | Entity reference |
| `xs:integer` | decimal | Whole numbers |
| `xs:nonPositiveInteger` | integer | 0, -1, -2, ... |
| `xs:negativeInteger` | nonPositiveInteger | -1, -2, -3, ... |
| `xs:long` | integer | -9223372036854775808 to 9223372036854775807 |
| `xs:int` | long | -2147483648 to 2147483647 |
| `xs:short` | int | -32768 to 32767 |
| `xs:byte` | short | -128 to 127 |
| `xs:nonNegativeInteger` | integer | 0, 1, 2, ... |
| `xs:unsignedLong` | nonNegativeInteger | 0 to 18446744073709551615 |
| `xs:unsignedInt` | unsignedLong | 0 to 4294967295 |
| `xs:unsignedShort` | unsignedInt | 0 to 65535 |
| `xs:unsignedByte` | unsignedShort | 0 to 255 |
| `xs:positiveInteger` | nonNegativeInteger | 1, 2, 3, ... |

## Restriction Facets

### String Facets
```xml
<xs:simpleType name="PhoneNumber">
  <xs:restriction base="xs:string">
    <xs:length value="10"/>              <!-- Exact length -->
    <xs:minLength value="5"/>            <!-- Minimum length -->
    <xs:maxLength value="20"/>           <!-- Maximum length -->
    <xs:pattern value="\d{3}-\d{3}-\d{4}"/>  <!-- Regex pattern -->
    <xs:whiteSpace value="collapse"/>    <!-- preserve|replace|collapse -->
  </xs:restriction>
</xs:simpleType>
```

### Numeric Facets
```xml
<xs:simpleType name="Percentage">
  <xs:restriction base="xs:decimal">
    <xs:minInclusive value="0"/>         <!-- >= 0 -->
    <xs:maxInclusive value="100"/>       <!-- <= 100 -->
    <xs:minExclusive value="-1"/>        <!-- > -1 -->
    <xs:maxExclusive value="101"/>       <!-- < 101 -->
    <xs:totalDigits value="5"/>          <!-- Total digit count -->
    <xs:fractionDigits value="2"/>       <!-- Decimal places -->
  </xs:restriction>
</xs:simpleType>
```

### Enumeration
```xml
<xs:simpleType name="Status">
  <xs:restriction base="xs:string">
    <xs:enumeration value="draft"/>
    <xs:enumeration value="pending"/>
    <xs:enumeration value="approved"/>
    <xs:enumeration value="rejected"/>
  </xs:restriction>
</xs:simpleType>
```

## Complex Type Patterns

### Sequence (Ordered Elements)
```xml
<xs:complexType name="PersonType">
  <xs:sequence>
    <xs:element name="FirstName" type="xs:string"/>
    <xs:element name="LastName" type="xs:string"/>
    <xs:element name="BirthDate" type="xs:date" minOccurs="0"/>
  </xs:sequence>
</xs:complexType>
```

### Choice (Alternative Elements)
```xml
<xs:complexType name="PaymentType">
  <xs:choice>
    <xs:element name="CreditCard" type="CreditCardType"/>
    <xs:element name="BankTransfer" type="BankTransferType"/>
    <xs:element name="PayPal" type="PayPalType"/>
  </xs:choice>
</xs:complexType>
```

### All (Unordered Elements)
```xml
<xs:complexType name="ConfigType">
  <xs:all>
    <xs:element name="Host" type="xs:string"/>
    <xs:element name="Port" type="xs:int"/>
    <xs:element name="Timeout" type="xs:int" minOccurs="0"/>
  </xs:all>
</xs:complexType>
```

### Mixed Content (Text + Elements)
```xml
<xs:complexType name="ParagraphType" mixed="true">
  <xs:sequence>
    <xs:element name="bold" type="xs:string" minOccurs="0" maxOccurs="unbounded"/>
    <xs:element name="italic" type="xs:string" minOccurs="0" maxOccurs="unbounded"/>
  </xs:sequence>
</xs:complexType>
```

### Simple Content (Text with Attributes)
```xml
<xs:complexType name="PriceType">
  <xs:simpleContent>
    <xs:extension base="xs:decimal">
      <xs:attribute name="currency" type="xs:string" use="required"/>
    </xs:extension>
  </xs:simpleContent>
</xs:complexType>
```

### Empty Element (Attributes Only)
```xml
<xs:complexType name="LineBreakType">
  <xs:attribute name="count" type="xs:int" default="1"/>
</xs:complexType>
```

## Attribute Declarations

### Basic Attributes
```xml
<xs:attribute name="id" type="xs:ID"/>
<xs:attribute name="version" type="xs:string" default="1.0"/>
<xs:attribute name="required" type="xs:boolean" use="required"/>
<xs:attribute name="optional" type="xs:string" use="optional"/>
<xs:attribute name="fixed" type="xs:string" fixed="constant"/>
```

### Attribute Groups
```xml
<xs:attributeGroup name="CommonAttributes">
  <xs:attribute name="id" type="xs:ID"/>
  <xs:attribute name="class" type="xs:string"/>
  <xs:attribute name="style" type="xs:string"/>
</xs:attributeGroup>

<xs:complexType name="DivType">
  <xs:sequence>...</xs:sequence>
  <xs:attributeGroup ref="CommonAttributes"/>
</xs:complexType>
```

## Element Groups

### Named Model Group
```xml
<xs:group name="AddressGroup">
  <xs:sequence>
    <xs:element name="Street" type="xs:string"/>
    <xs:element name="City" type="xs:string"/>
    <xs:element name="PostalCode" type="xs:string"/>
    <xs:element name="Country" type="xs:string"/>
  </xs:sequence>
</xs:group>

<xs:complexType name="CustomerType">
  <xs:sequence>
    <xs:element name="Name" type="xs:string"/>
    <xs:group ref="AddressGroup"/>
  </xs:sequence>
</xs:complexType>
```

## Type Derivation

### Extension (Adding Elements/Attributes)
```xml
<xs:complexType name="EmployeeType">
  <xs:complexContent>
    <xs:extension base="PersonType">
      <xs:sequence>
        <xs:element name="EmployeeId" type="xs:string"/>
        <xs:element name="HireDate" type="xs:date"/>
      </xs:sequence>
      <xs:attribute name="department" type="xs:string"/>
    </xs:extension>
  </xs:complexContent>
</xs:complexType>
```

### Restriction (Narrowing Base Type)
```xml
<xs:complexType name="USAddressType">
  <xs:complexContent>
    <xs:restriction base="AddressType">
      <xs:sequence>
        <xs:element name="Street" type="xs:string"/>
        <xs:element name="City" type="xs:string"/>
        <xs:element name="State" type="USStateType"/>
        <xs:element name="ZipCode" type="ZipCodeType"/>
      </xs:sequence>
    </xs:restriction>
  </xs:complexContent>
</xs:complexType>
```

## Identity Constraints

### Unique
```xml
<xs:element name="Employees">
  <xs:complexType>
    <xs:sequence>
      <xs:element name="Employee" maxOccurs="unbounded">
        <xs:complexType>
          <xs:sequence>...</xs:sequence>
          <xs:attribute name="id" type="xs:string"/>
        </xs:complexType>
      </xs:element>
    </xs:sequence>
  </xs:complexType>
  <xs:unique name="uniqueEmployeeId">
    <xs:selector xpath="Employee"/>
    <xs:field xpath="@id"/>
  </xs:unique>
</xs:element>
```

### Key and KeyRef
```xml
<xs:element name="Company">
  <xs:complexType>
    <xs:sequence>
      <xs:element name="Departments">...</xs:element>
      <xs:element name="Employees">...</xs:element>
    </xs:sequence>
  </xs:complexType>

  <!-- Primary key -->
  <xs:key name="deptKey">
    <xs:selector xpath="Departments/Department"/>
    <xs:field xpath="@code"/>
  </xs:key>

  <!-- Foreign key reference -->
  <xs:keyref name="deptRef" refer="deptKey">
    <xs:selector xpath="Employees/Employee"/>
    <xs:field xpath="@departmentCode"/>
  </xs:keyref>
</xs:element>
```

## Schema Composition

### Include (Same Namespace)
```xml
<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"
           targetNamespace="http://example.com/order">
  <xs:include schemaLocation="common-types.xsd"/>
</xs:schema>
```

### Import (Different Namespace)
```xml
<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"
           xmlns:cust="http://example.com/customer"
           targetNamespace="http://example.com/order">
  <xs:import namespace="http://example.com/customer"
             schemaLocation="customer.xsd"/>
  <xs:element name="CustomerRef" type="cust:CustomerType"/>
</xs:schema>
```

### Redefine (Override Types)
```xml
<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">
  <xs:redefine schemaLocation="base-types.xsd">
    <xs:complexType name="AddressType">
      <xs:complexContent>
        <xs:extension base="AddressType">
          <xs:sequence>
            <xs:element name="Country" type="xs:string"/>
          </xs:sequence>
        </xs:extension>
      </xs:complexContent>
    </xs:complexType>
  </xs:redefine>
</xs:schema>
```

## Common Patterns

### List Type
```xml
<xs:simpleType name="IntegerList">
  <xs:list itemType="xs:integer"/>
</xs:simpleType>
<!-- Usage: "1 2 3 4 5" -->
```

### Union Type
```xml
<xs:simpleType name="DateOrDateTime">
  <xs:union memberTypes="xs:date xs:dateTime"/>
</xs:simpleType>
```

### Substitution Groups
```xml
<xs:element name="Pet" type="PetType" abstract="true"/>
<xs:element name="Dog" substitutionGroup="Pet" type="DogType"/>
<xs:element name="Cat" substitutionGroup="Pet" type="CatType"/>
```

### Any Element (Extensibility)
```xml
<xs:complexType name="ExtensibleType">
  <xs:sequence>
    <xs:element name="KnownElement" type="xs:string"/>
    <xs:any namespace="##other" processContents="lax"
            minOccurs="0" maxOccurs="unbounded"/>
  </xs:sequence>
  <xs:anyAttribute namespace="##other" processContents="lax"/>
</xs:complexType>
```
