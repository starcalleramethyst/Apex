/**
 * @description Test class for WSMInvocableFullNameParser
 *              Tests various name parsing scenarios including edge cases
 * @author Zachary Byrd
 * @date 2024-12-24
 */
@IsTest
private class WSMInvocableFullNameParserTest {

    // ============================================================================
    // TEST DATA SETUP
    // ============================================================================

    /**
     * @description Helper method to create a single input for testing
     * @param fullName The full name to parse
     * @return List containing a single NameParserInput
     */
    private static List<WSMInvocableFullNameParser.NameParserInput> createInput(String fullName) {
        WSMInvocableFullNameParser.NameParserInput input = new WSMInvocableFullNameParser.NameParserInput();
        input.fullName = fullName;
        return new List<WSMInvocableFullNameParser.NameParserInput>{ input };
    }

    /**
     * @description Helper method to parse a name and return the first output
     * @param fullName The full name to parse
     * @return The parsed NameParserOutput
     */
    private static WSMInvocableFullNameParser.NameParserOutput parseAndGetResult(String fullName) {
        List<WSMInvocableFullNameParser.NameParserOutput> outputs = WSMInvocableFullNameParser.parseNames(createInput(fullName));
        return outputs[0];
    }

    // ============================================================================
    // BASIC NAME PARSING TESTS
    // ============================================================================

    /**
     * @description Test parsing a simple first and last name
     */
    @IsTest
    static void testSimpleFirstLastName() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('John Smith');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed');
        Assert.isNull(output.salutation, 'Should have no salutation');
        Assert.areEqual('John', output.firstName, 'First name should be John');
        Assert.isNull(output.middleName, 'Should have no middle name');
        Assert.areEqual('Smith', output.lastName, 'Last name should be Smith');
        Assert.isNull(output.suffix, 'Should have no suffix');
    }

    /**
     * @description Test parsing first, middle, and last name
     */
    @IsTest
    static void testFirstMiddleLastName() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('John Michael Smith');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed');
        Assert.areEqual('John', output.firstName, 'First name should be John');
        Assert.areEqual('Michael', output.middleName, 'Middle name should be Michael');
        Assert.areEqual('Smith', output.lastName, 'Last name should be Smith');
    }

    /**
     * @description Test parsing single name only
     */
    @IsTest
    static void testSingleName() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('Madonna');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed');
        Assert.areEqual('Madonna', output.firstName, 'First name should be Madonna');
        Assert.isNull(output.lastName, 'Should have no last name');
    }

    /**
     * @description Test multiple middle names
     */
    @IsTest
    static void testMultipleMiddleNames() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('Mary Jane Elizabeth Anne Watson');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed');
        Assert.areEqual('Mary', output.firstName, 'First name should be Mary');
        Assert.areEqual('Jane Elizabeth Anne', output.middleName, 'Middle names should be combined');
        Assert.areEqual('Watson', output.lastName, 'Last name should be Watson');
    }

    // ============================================================================
    // SALUTATION TESTS
    // ============================================================================

    /**
     * @description Test parsing name with salutation
     */
    @IsTest
    static void testNameWithSalutation() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('Dr. Jane Elizabeth Doe');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed');
        Assert.areEqual('Dr.', output.salutation, 'Salutation should be Dr.');
        Assert.areEqual('Jane', output.firstName, 'First name should be Jane');
        Assert.areEqual('Elizabeth', output.middleName, 'Middle name should be Elizabeth');
        Assert.areEqual('Doe', output.lastName, 'Last name should be Doe');
    }

    /**
     * @description Test parsing with various salutation formats
     */
    @IsTest
    static void testVariousSalutations() {
        List<WSMInvocableFullNameParser.NameParserInput> inputs = new List<WSMInvocableFullNameParser.NameParserInput>();

        WSMInvocableFullNameParser.NameParserInput input1 = new WSMInvocableFullNameParser.NameParserInput();
        input1.fullName = 'Mrs Jane Doe';
        inputs.add(input1);

        WSMInvocableFullNameParser.NameParserInput input2 = new WSMInvocableFullNameParser.NameParserInput();
        input2.fullName = 'Professor Albert Einstein';
        inputs.add(input2);

        WSMInvocableFullNameParser.NameParserInput input3 = new WSMInvocableFullNameParser.NameParserInput();
        input3.fullName = 'Rev Martin Luther King';
        inputs.add(input3);

        Test.startTest();
        List<WSMInvocableFullNameParser.NameParserOutput> outputs = WSMInvocableFullNameParser.parseNames(inputs);
        Test.stopTest();

        Assert.areEqual(3, outputs.size(), 'Should return three outputs');

        Assert.areEqual('Mrs.', outputs[0].salutation, 'First salutation should be Mrs.');
        Assert.areEqual('Jane', outputs[0].firstName, 'First name should be Jane');

        Assert.areEqual('Professor', outputs[1].salutation, 'Second salutation should be Professor');
        Assert.areEqual('Albert', outputs[1].firstName, 'First name should be Albert');

        Assert.areEqual('Rev.', outputs[2].salutation, 'Third salutation should be Rev.');
        Assert.areEqual('Martin', outputs[2].firstName, 'First name should be Martin');
    }

    /**
     * @description Test parsing military-style salutations
     */
    @IsTest
    static void testMilitarySalutations() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('General George Patton');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed');
        Assert.areEqual('General', output.salutation, 'Salutation should be General');
        Assert.areEqual('George', output.firstName, 'First name should be George');
        Assert.areEqual('Patton', output.lastName, 'Last name should be Patton');
    }

    // ============================================================================
    // SUFFIX TESTS
    // ============================================================================

    /**
     * @description Test parsing name with suffix
     */
    @IsTest
    static void testNameWithSuffix() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('Robert James Wilson Jr.');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed. Error: ' + output.errorMessage);
        Assert.areEqual('Robert', output.firstName, 'First name should be Robert');
        Assert.areEqual('James', output.middleName, 'Middle name should be James');
        Assert.areEqual('Wilson', output.lastName, 'Last name should be Wilson');
        Assert.areEqual('Jr.', output.suffix, 'Suffix should be Jr.');
    }

    /**
     * @description Test parsing name with salutation and suffix
     */
    @IsTest
    static void testNameWithSalutationAndSuffix() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('Mr. William Henry Gates III');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed. Error: ' + output.errorMessage);
        Assert.areEqual('Mr.', output.salutation, 'Salutation should be Mr.');
        Assert.areEqual('William', output.firstName, 'First name should be William');
        Assert.areEqual('Henry', output.middleName, 'Middle name should be Henry');
        Assert.areEqual('Gates', output.lastName, 'Last name should be Gates');
        Assert.areEqual('III', output.suffix, 'Suffix should be III');
    }

    /**
     * @description Test parsing name with multiple suffixes
     */
    @IsTest
    static void testMultipleSuffixes() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('John Smith MD PhD');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed. Error: ' + output.errorMessage);
        Assert.areEqual('John', output.firstName, 'First name should be John');
        Assert.areEqual('Smith', output.lastName, 'Last name should be Smith');
        Assert.areEqual('MD PhD', output.suffix, 'Suffix should be MD PhD');
    }

    /**
     * @description Test parsing with Esquire suffix
     */
    @IsTest
    static void testEsquireSuffix() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('Jane Smith Esq');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed. Error: ' + output.errorMessage);
        Assert.areEqual('Jane', output.firstName, 'First name should be Jane');
        Assert.areEqual('Smith', output.lastName, 'Last name should be Smith');
        Assert.areEqual('Esq.', output.suffix, 'Suffix should be Esq.');
    }

    // ============================================================================
    // SPECIAL NAME FORMAT TESTS
    // ============================================================================

    /**
     * @description Test parsing hyphenated last name
     */
    @IsTest
    static void testHyphenatedLastName() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('Sarah Jane Smith-Johnson');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed');
        Assert.areEqual('Sarah', output.firstName, 'First name should be Sarah');
        Assert.areEqual('Jane', output.middleName, 'Middle name should be Jane');
        Assert.areEqual('Smith-Johnson', output.lastName, 'Last name should be Smith-Johnson');
    }

    /**
     * @description Test parsing compound last name with prefix
     */
    @IsTest
    static void testCompoundLastName() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('Ludwig van Beethoven');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed');
        Assert.areEqual('Ludwig', output.firstName, 'First name should be Ludwig');
        Assert.isNull(output.middleName, 'Should have no middle name');
        Assert.areEqual('Van Beethoven', output.lastName, 'Last name should be Van Beethoven');
    }

    /**
     * @description Test parsing name with apostrophe (Irish name)
     */
    @IsTest
    static void testApostropheName() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('Patrick O\'Brien');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed');
        Assert.areEqual('Patrick', output.firstName, 'First name should be Patrick');
        Assert.areEqual('O\'Brien', output.lastName, 'Last name should be O\'Brien');
    }

    /**
     * @description Test parsing McDonald-style name
     */
    @IsTest
    static void testMcName() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('Ronald McDonald');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed');
        Assert.areEqual('Ronald', output.firstName, 'First name should be Ronald');
        Assert.areEqual('McDonald', output.lastName, 'Last name should be McDonald');
    }

    /**
     * @description Test parsing MacArthur-style name
     */
    @IsTest
    static void testMacName() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('Douglas MacArthur');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed');
        Assert.areEqual('Douglas', output.firstName, 'First name should be Douglas');
        Assert.areEqual('MacArthur', output.lastName, 'Last name should be MacArthur');
    }

    /**
     * @description Test parsing De La Cruz style compound name
     */
    @IsTest
    static void testDeLaCruzName() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('Maria Elena de la Cruz');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed');
        Assert.areEqual('Maria', output.firstName, 'First name should be Maria');
        Assert.areEqual('Elena', output.middleName, 'Middle name should be Elena');
        Assert.isNotNull(output.lastName, 'Last name should not be null');
    }

    // ============================================================================
    // INPUT NORMALIZATION TESTS
    // ============================================================================

    /**
     * @description Test parsing name with extra whitespace
     */
    @IsTest
    static void testExtraWhitespace() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('   John    Michael    Smith   ');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed');
        Assert.areEqual('John', output.firstName, 'First name should be John');
        Assert.areEqual('Michael', output.middleName, 'Middle name should be Michael');
        Assert.areEqual('Smith', output.lastName, 'Last name should be Smith');
    }

    /**
     * @description Test parsing name with lowercase input
     */
    @IsTest
    static void testLowercaseInput() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('dr john smith jr');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed. Error: ' + output.errorMessage);
        Assert.areEqual('Dr.', output.salutation, 'Salutation should be Dr.');
        Assert.areEqual('John', output.firstName, 'First name should be John');
        Assert.areEqual('Smith', output.lastName, 'Last name should be Smith');
        Assert.areEqual('Jr.', output.suffix, 'Suffix should be Jr.');
    }

    /**
     * @description Test parsing name with uppercase input
     */
    @IsTest
    static void testUppercaseInput() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('MR JOHN MICHAEL SMITH III');
        Test.stopTest();

        Assert.isTrue(output.success, 'Parsing should succeed. Error: ' + output.errorMessage);
        Assert.areEqual('Mr.', output.salutation, 'Salutation should be Mr.');
        Assert.areEqual('John', output.firstName, 'First name should be John');
        Assert.areEqual('Michael', output.middleName, 'Middle name should be Michael');
        Assert.areEqual('Smith', output.lastName, 'Last name should be Smith');
        Assert.areEqual('III', output.suffix, 'Suffix should be III');
    }

    // ============================================================================
    // ERROR HANDLING TESTS
    // ============================================================================

    /**
     * @description Test empty name handling
     */
    @IsTest
    static void testEmptyName() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult('');
        Test.stopTest();

        Assert.isFalse(output.success, 'Parsing should fail');
        Assert.areEqual('Full name cannot be empty', output.errorMessage, 'Should have correct error message');
    }

    /**
     * @description Test null name handling
     */
    @IsTest
    static void testNullName() {
        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult(null);
        Test.stopTest();

        Assert.isFalse(output.success, 'Parsing should fail');
        Assert.areEqual('Full name cannot be empty', output.errorMessage, 'Should have correct error message');
    }

    /**
     * @description Test name exceeding 80 character limit
     */
    @IsTest
    static void testNameTooLong() {
        // Create a name longer than 80 characters
        String longName = 'Dr. Alexander Bartholomew Christopher Davidson the Third Esquire of the United States';

        Test.startTest();
        WSMInvocableFullNameParser.NameParserOutput output = parseAndGetResult(longName);
        Test.stopTest();

        Assert.isFalse(output.success, 'Parsing should fail');
        Assert.areEqual('Full name exceeds 80 character limit', output.errorMessage, 'Should have correct error message');
    }

    // ============================================================================
    // BULK PROCESSING TESTS
    // ============================================================================

    /**
     * @description Test bulk processing of multiple names
     */
    @IsTest
    static void testBulkProcessing() {
        List<WSMInvocableFullNameParser.NameParserInput> inputs = new List<WSMInvocableFullNameParser.NameParserInput>();

        for (Integer i = 0; i < 200; i++) {
            WSMInvocableFullNameParser.NameParserInput input = new WSMInvocableFullNameParser.NameParserInput();
            input.fullName = 'John Doe ' + i;
            inputs.add(input);
        }

        Test.startTest();
        List<WSMInvocableFullNameParser.NameParserOutput> outputs = WSMInvocableFullNameParser.parseNames(inputs);
        Test.stopTest();

        Assert.areEqual(200, outputs.size(), 'Should return 200 outputs');

        for (WSMInvocableFullNameParser.NameParserOutput output : outputs) {
            Assert.isTrue(output.success, 'All parsing should succeed');
        }
    }
}
