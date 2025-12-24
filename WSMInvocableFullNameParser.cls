/**
 * @description Invocable Apex action to parse a full name string into its components:
 *              Salutation, First Name, Middle Name, Last Name, and Suffix.
 *              Callable from Screen Flows and other automation tools.
 * @author Zachary Byrd
 * @date 2024-12-24
 */
public with sharing class WSMInvocableFullNameParser {

    // ============================================================================
    // CONSTANTS - Error Messages
    // ============================================================================
    private static final String ERROR_EMPTY_NAME = 'Full name cannot be empty';
    private static final String ERROR_NAME_TOO_LONG = 'Full name exceeds 80 character limit';
    private static final String ERROR_NO_VALID_CHARS = 'Name contains no valid characters';
    private static final String ERROR_PARSE_FAILED = 'Unable to parse name parts';
    private static final String ERROR_PREFIX = 'Error parsing name: ';

    private static final Integer MAX_NAME_LENGTH = 80;

    // ============================================================================
    // CONSTANTS - Salutations (case-insensitive matching)
    // ============================================================================
    private static final Set<String> SALUTATIONS = new Set<String>{
        'mr', 'mrs', 'ms', 'miss', 'dr',
        'prof', 'professor', 'rev', 'reverend',
        'fr', 'father', 'sister', 'pastor',
        'rabbi', 'hon', 'honorable', 'mx', 'judge',
        'capt', 'captain', 'col', 'colonel',
        'lt', 'lieutenant', 'sgt', 'sergeant',
        'gen', 'general', 'maj', 'major',
        'sir', 'dame', 'lord', 'lady'
    };

    // ============================================================================
    // CONSTANTS - Suffixes (case-insensitive matching)
    // ============================================================================
    private static final Set<String> SUFFIXES = new Set<String>{
        'jr', 'junior', 'sr', 'senior',
        'i', 'ii', 'iii', 'iv', 'v', 'vi', 'vii', 'viii',
        '1st', '2nd', '3rd', '4th', '5th',
        'md', 'phd', 'esq',
        'dds', 'dmd', 'do',
        'rn', 'lpn', 'np',
        'cpa', 'jd', 'llm',
        'mba', 'ma', 'ms',
        'bs', 'ba', 'bfa',
        'mfa', 'edd', 'psyd',
        'dvm', 'pe', 'ra',
        'ret', 'retired', 'usn', 'usa', 'usmc', 'usaf',
        'apr', 'rph', 'cfo', 'ceo', 'coo', 'cto'
    };

    // ============================================================================
    // CONSTANTS - Compound Last Name Prefixes (case-insensitive)
    // ============================================================================
    private static final Set<String> COMPOUND_PREFIXES = new Set<String>{
        'van', 'von', 'de', 'del', 'della', 'di', 'da', 'le', 'la',
        'el', 'al', 'ben', 'bin', 'ibn', 'mac', 'mc', 'st',
        'san', 'santa', 'dos', 'das', 'du', 'den', 'der', 'ten', 'ter',
        'vander', 'vonder'
    };

    // ============================================================================
    // CONSTANTS - Formatting Maps (static to avoid recreation on each call)
    // ============================================================================
    private static final Map<String, String> SALUTATION_FORMATS = new Map<String, String>{
        'mr' => 'Mr.',
        'mrs' => 'Mrs.',
        'ms' => 'Ms.',
        'miss' => 'Miss',
        'dr' => 'Dr.',
        'prof' => 'Prof.',
        'professor' => 'Professor',
        'rev' => 'Rev.',
        'reverend' => 'Reverend',
        'fr' => 'Fr.',
        'father' => 'Father',
        'sister' => 'Sister',
        'pastor' => 'Pastor',
        'rabbi' => 'Rabbi',
        'hon' => 'Hon.',
        'honorable' => 'Honorable',
        'mx' => 'Mx.',
        'judge' => 'Judge',
        'capt' => 'Capt.',
        'captain' => 'Captain',
        'col' => 'Col.',
        'colonel' => 'Colonel',
        'lt' => 'Lt.',
        'lieutenant' => 'Lieutenant',
        'sgt' => 'Sgt.',
        'sergeant' => 'Sergeant',
        'gen' => 'Gen.',
        'general' => 'General',
        'maj' => 'Maj.',
        'major' => 'Major',
        'sir' => 'Sir',
        'dame' => 'Dame',
        'lord' => 'Lord',
        'lady' => 'Lady'
    };

    private static final Map<String, String> SUFFIX_FORMATS = new Map<String, String>{
        'jr' => 'Jr.',
        'junior' => 'Jr.',
        'sr' => 'Sr.',
        'senior' => 'Sr.',
        'i' => 'I',
        'ii' => 'II',
        'iii' => 'III',
        'iv' => 'IV',
        'v' => 'V',
        'vi' => 'VI',
        'vii' => 'VII',
        'viii' => 'VIII',
        '1st' => 'I',
        '2nd' => 'II',
        '3rd' => 'III',
        '4th' => 'IV',
        '5th' => 'V',
        'md' => 'MD',
        'phd' => 'PhD',
        'esq' => 'Esq.',
        'dds' => 'DDS',
        'dmd' => 'DMD',
        'do' => 'DO',
        'rn' => 'RN',
        'lpn' => 'LPN',
        'np' => 'NP',
        'cpa' => 'CPA',
        'jd' => 'JD',
        'llm' => 'LLM',
        'mba' => 'MBA',
        'ma' => 'MA',
        'ms' => 'MS',
        'bs' => 'BS',
        'ba' => 'BA',
        'bfa' => 'BFA',
        'mfa' => 'MFA',
        'edd' => 'EdD',
        'psyd' => 'PsyD',
        'dvm' => 'DVM',
        'pe' => 'PE',
        'ra' => 'RA',
        'ret' => 'Ret.',
        'retired' => 'Ret.',
        'usn' => 'USN',
        'usa' => 'USA',
        'usmc' => 'USMC',
        'usaf' => 'USAF',
        'apr' => 'APR',
        'rph' => 'RPh',
        'cfo' => 'CFO',
        'ceo' => 'CEO',
        'coo' => 'COO',
        'cto' => 'CTO'
    };
    
    /**
     * @description Input wrapper class for the invocable method
     */
    public class NameParserInput {
        @InvocableVariable(label='Full Name' description='The full name string to parse (max 80 characters)' required=true)
        public String fullName;
    }
    
    /**
     * @description Output wrapper class for the invocable method
     */
    public class NameParserOutput {
        @InvocableVariable(label='Salutation' description='The salutation/title (e.g., Mr., Mrs., Dr.)')
        public String salutation;
        
        @InvocableVariable(label='First Name' description='The first/given name')
        public String firstName;
        
        @InvocableVariable(label='Middle Name' description='The middle name(s)')
        public String middleName;
        
        @InvocableVariable(label='Last Name' description='The last/family name')
        public String lastName;
        
        @InvocableVariable(label='Suffix' description='The suffix (e.g., Jr., III, PhD)')
        public String suffix;
        
        @InvocableVariable(label='Success' description='Whether the parsing was successful')
        public Boolean success;
        
        @InvocableVariable(label='Error Message' description='Error message if parsing failed')
        public String errorMessage;
    }
    
    /**
     * @description Main invocable method to parse full names
     * @param inputs List of NameParserInput containing full names to parse
     * @return List of NameParserOutput containing parsed name components
     */
    @InvocableMethod(
        label='Parse Full Name'
        description='Parses a full name string into Salutation, First, Middle, Last, and Suffix components'
        category='Name Utilities'
    )
    public static List<NameParserOutput> parseNames(List<NameParserInput> inputs) {
        List<NameParserOutput> outputs = new List<NameParserOutput>();
        
        for (NameParserInput input : inputs) {
            outputs.add(parseSingleName(input.fullName));
        }
        
        return outputs;
    }
    
    /**
     * @description Parses a single full name string into its components
     * @param fullName The full name string to parse
     * @return NameParserOutput containing the parsed components
     */
    private static NameParserOutput parseSingleName(String fullName) {
        NameParserOutput output = new NameParserOutput();
        output.success = true;

        // Validate input
        if (String.isBlank(fullName)) {
            output.success = false;
            output.errorMessage = ERROR_EMPTY_NAME;
            return output;
        }

        // Enforce character limit
        if (fullName.length() > MAX_NAME_LENGTH) {
            output.success = false;
            output.errorMessage = ERROR_NAME_TOO_LONG;
            return output;
        }

        try {
            // Clean and normalize the input
            String cleanedName = cleanName(fullName);

            if (String.isBlank(cleanedName)) {
                output.success = false;
                output.errorMessage = ERROR_NO_VALID_CHARS;
                return output;
            }

            // Split into parts
            List<String> nameParts = splitNameParts(cleanedName);

            if (nameParts.isEmpty()) {
                output.success = false;
                output.errorMessage = ERROR_PARSE_FAILED;
                return output;
            }

            // Extract components
            extractNameComponents(nameParts, output);

        } catch (Exception e) {
            output.success = false;
            output.errorMessage = ERROR_PREFIX + e.getMessage();
        }

        return output;
    }
    
    /**
     * @description Cleans and normalizes the input name string
     * @param name The raw name string
     * @return Cleaned name string
     */
    private static String cleanName(String name) {
        // Trim whitespace
        String cleaned = name.trim();
        
        // Replace multiple spaces with single space
        cleaned = cleaned.replaceAll('\\s+', ' ');
        
        // Remove any control characters but keep apostrophes, hyphens, periods, and commas
        // Build allowed characters pattern
        String allowedPattern = '[^a-zA-Z\\s.\\-\',]';
        cleaned = cleaned.replaceAll(allowedPattern, '');
        
        return cleaned.trim();
    }
    
    /**
     * @description Splits the name into individual parts, handling commas
     * @param name The cleaned name string
     * @return List of name parts
     */
    private static List<String> splitNameParts(String name) {
        List<String> parts = new List<String>();
        
        // Check for "Last, First Middle" format
        if (name.contains(',')) {
            List<String> commaParts = name.split(',');
            if (commaParts.size() >= 2) {
                // Rearrange to "First Middle Last" format
                String lastName = commaParts[0].trim();
                String remainder = commaParts[1].trim();
                
                // Check if there's a suffix after second comma
                String suffix = '';
                if (commaParts.size() > 2) {
                    suffix = commaParts[2].trim();
                }
                
                // Split the remainder into parts
                List<String> remainderParts = remainder.split('\\s+');
                parts.addAll(remainderParts);
                parts.add(lastName);
                
                if (String.isNotBlank(suffix)) {
                    parts.add(suffix);
                }
                
                return parts;
            }
        }
        
        // Standard space-separated format
        parts = name.split('\\s+');
        return parts;
    }
    
    /**
     * @description Extracts name components from the list of name parts
     * @param parts List of name parts
     * @param output The output object to populate
     */
    private static void extractNameComponents(List<String> parts, NameParserOutput output) {
        Integer startIndex = 0;
        Integer endIndex = parts.size();
        
        // Extract salutation (if present at the start)
        if (parts.size() > 0 && isSalutation(parts[0])) {
            output.salutation = formatSalutation(parts[0]);
            startIndex = 1;
        }
        
        // Extract suffix(es) (if present at the end)
        // First, find where suffixes start by scanning backward
        Integer suffixStartIndex = endIndex;
        while (suffixStartIndex > startIndex && isSuffix(parts[suffixStartIndex - 1])) {
            suffixStartIndex--;
        }
        
        // Build suffix list in correct order (from suffixStartIndex to endIndex)
        if (suffixStartIndex < endIndex) {
            List<String> suffixList = new List<String>();
            for (Integer i = suffixStartIndex; i < endIndex; i++) {
                suffixList.add(formatSuffix(parts[i]));
            }
            output.suffix = String.join(suffixList, ' ');
            endIndex = suffixStartIndex;
        }
        
        // Remaining parts are first, middle, and last names
        List<String> nameParts = new List<String>();
        for (Integer i = startIndex; i < endIndex; i++) {
            nameParts.add(parts[i]);
        }
        
        if (nameParts.isEmpty()) {
            return;
        }
        
        // Handle different scenarios based on number of remaining parts
        if (nameParts.size() == 1) {
            // Only one name - assume it's the first name
            output.firstName = formatName(nameParts[0]);
        } else if (nameParts.size() == 2) {
            // Two names - first and last
            output.firstName = formatName(nameParts[0]);
            output.lastName = formatName(nameParts[1]);
        } else {
            // Three or more names - need to determine compound last names
            output.firstName = formatName(nameParts[0]);
            
            // Check for compound last name
            Integer lastNameStart = findLastNameStart(nameParts);
            
            // Build middle name (everything between first and last name start)
            List<String> middleParts = new List<String>();
            for (Integer i = 1; i < lastNameStart; i++) {
                middleParts.add(formatName(nameParts[i]));
            }
            if (!middleParts.isEmpty()) {
                output.middleName = String.join(middleParts, ' ');
            }
            
            // Build last name
            List<String> lastParts = new List<String>();
            for (Integer i = lastNameStart; i < nameParts.size(); i++) {
                lastParts.add(formatName(nameParts[i]));
            }
            output.lastName = String.join(lastParts, ' ');
        }
    }
    
    /**
     * @description Finds the starting index of the last name, accounting for compound prefixes
     * @param parts List of name parts (excluding salutation and suffix)
     * @return Index where the last name begins
     */
    private static Integer findLastNameStart(List<String> parts) {
        if (parts.size() <= 2) {
            return parts.size() - 1;
        }
        
        // Start from the last position as the initial last name start
        Integer lastNameStart = parts.size() - 1;
        
        // Scan backward to find consecutive compound prefixes (e.g., "de la Cruz")
        for (Integer i = parts.size() - 2; i >= 1; i--) {
            String part = parts[i].toLowerCase().replace('.', '');
            if (COMPOUND_PREFIXES.contains(part)) {
                // Found a compound prefix - extends the last name backward
                lastNameStart = i;
            } else {
                // Not a compound prefix - stop looking
                break;
            }
        }
        
        return lastNameStart;
    }
    
    /**
     * @description Checks if a string is a recognized salutation
     * @param str The string to check
     * @return True if it's a salutation
     */
    private static Boolean isSalutation(String str) {
        if (String.isBlank(str)) {
            return false;
        }
        return SALUTATIONS.contains(str.toLowerCase().replace('.', ''));
    }
    
    /**
     * @description Checks if a string is a recognized suffix
     * @param str The string to check
     * @return True if it's a suffix
     */
    private static Boolean isSuffix(String str) {
        if (String.isBlank(str)) {
            return false;
        }
        // Normalize: lowercase and remove periods for comparison
        String normalized = str.toLowerCase().replace('.', '');
        return SUFFIXES.contains(normalized);
    }
    
    /**
     * @description Formats a salutation to proper case using static format map
     * @param salutation The raw salutation
     * @return Formatted salutation
     */
    private static String formatSalutation(String salutation) {
        if (String.isBlank(salutation)) {
            return null;
        }

        String lower = salutation.toLowerCase().replace('.', '');
        return SALUTATION_FORMATS.containsKey(lower) ? SALUTATION_FORMATS.get(lower) : capitalizeFirst(salutation);
    }

    /**
     * @description Formats a suffix to proper case using static format map
     * @param suffix The raw suffix
     * @return Formatted suffix
     */
    private static String formatSuffix(String suffix) {
        if (String.isBlank(suffix)) {
            return null;
        }

        String lower = suffix.toLowerCase().replace('.', '');
        return SUFFIX_FORMATS.containsKey(lower) ? SUFFIX_FORMATS.get(lower) : suffix.toUpperCase();
    }
    
    /**
     * @description Formats a name part to proper case, handling special cases
     * @param name The raw name part
     * @return Formatted name
     */
    private static String formatName(String name) {
        if (String.isBlank(name)) {
            return null;
        }
        
        // Handle hyphenated names
        if (name.contains('-')) {
            List<String> hyphenParts = name.split('-');
            List<String> formattedParts = new List<String>();
            for (String part : hyphenParts) {
                formattedParts.add(capitalizeFirst(part));
            }
            return String.join(formattedParts, '-');
        }
        
        // Handle names starting with O' (O'Brien, O'Connor)
        if (name.toLowerCase().startsWith('o\'') && name.length() > 2) {
            return 'O\'' + capitalizeFirst(name.substring(2));
        }
        
        // Handle Mc and Mac names (McDonald, MacArthur)
        String lower = name.toLowerCase();
        if (lower.startsWith('mc') && name.length() > 2) {
            return 'Mc' + capitalizeFirst(name.substring(2));
        }
        if (lower.startsWith('mac') && name.length() > 3) {
            // Be careful - not all Mac names have capital after (e.g., Mack)
            // Only capitalize if the result looks like a compound name
            String remainder = name.substring(3);
            if (remainder.length() >= 2) {
                return 'Mac' + capitalizeFirst(remainder);
            }
        }
        
        // Standard capitalization
        return capitalizeFirst(name);
    }
    
    /**
     * @description Capitalizes the first letter of a string
     * @param str The string to capitalize
     * @return String with first letter capitalized
     */
    private static String capitalizeFirst(String str) {
        if (String.isBlank(str)) {
            return str;
        }
        if (str.length() == 1) {
            return str.toUpperCase();
        }
        return str.substring(0, 1).toUpperCase() + str.substring(1).toLowerCase();
    }
}
