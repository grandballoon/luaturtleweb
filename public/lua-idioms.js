// lua-idioms.js
// The Lua language snippets shown in the command palette's Lua tab.
// Pure data: an array of section objects, each with a title and an array
// of items. Each item has a name (the row's label), an about (the
// description), and a code snippet (what the Insert button puts in the
// editor and the detail pane shows).

export const LUA_IDIOMS = [
    {
        title: 'Loops',
        items: [
            {
                name: 'for i = 1, n',
                about: 'Count from 1 to n.',
                code: 'for i = 1, 10 do\n  print(i)\nend',
            },
            {
                name: 'for i = start, stop, step',
                about: 'Count with a step: down with a negative step, or by twos, threes, etc.',
                code: 'for i = 10, 1, -1 do\n  print(i)\nend',
            },
            {
                name: 'for i, v in ipairs(t)',
                about: 'Walk a list in order: i is the position, v is the value.',
                code: 'local fruits = {"apple", "banana", "cherry"}\nfor i, v in ipairs(fruits) do\n  print(i, v)\nend',
            },
            {
                name: 'for k, v in pairs(t)',
                about: 'Walk every key in a table, in no particular order.',
                code: 'local person = {name = "Ada", age = 36}\nfor k, v in pairs(person) do\n  print(k, v)\nend',
            },
            {
                name: 'while',
                about: 'Repeat while a condition is true.',
                code: 'local n = 1\nwhile n <= 100 do\n  n = n * 2\nend\nprint(n)',
            },
            {
                name: 'repeat .. until',
                about: 'Run at least once, then repeat until a condition is true.',
                code: 'local n = 1\nrepeat\n  n = n * 2\nuntil n > 100\nprint(n)',
            },
        ],
    },
    {
        title: 'Control Flow',
        items: [
            {
                name: 'if / elseif / else',
                about: 'Branch on conditions: the first true branch runs.',
                code: 'if x > 0 then\n  print("positive")\nelseif x < 0 then\n  print("negative")\nelse\n  print("zero")\nend',
            },
            {
                name: 'a and b or c',
                about: 'A ternary-like idiom: b when a is truthy, c otherwise. b must not be false or nil.',
                code: 'local label = (n == 1) and "item" or "items"',
            },
            {
                name: 'x = x or default',
                about: 'Default value: use x if it is truthy, otherwise use the default.',
                code: 'local color = color or "red"',
            },
            {
                name: 'if not x then return end',
                about: 'Guard clause: return early when a condition is not met.',
                code: 'if not filename then return end',
            },
        ],
    },
    {
        title: 'Tables',
        items: [
            {
                name: '{value, ...}',
                about: 'A list: values in order, numbered from 1.',
                code: 'local colors = {"red", "green", "blue"}',
            },
            {
                name: '{key = value, ...}',
                about: 'A record: named fields, like a struct or object.',
                code: 'local point = {x = 10, y = 20}',
            },
            {
                name: 'set[item] = true',
                about: 'A set: keys that are present, with true as a placeholder value.',
                code: 'local seen = {}\nfor _, v in ipairs(items) do\n  seen[v] = true\nend',
            },
            {
                name: 'counts[key] = (counts[key] or 0) + 1',
                about: 'A counter: tally up how many times each key appears.',
                code: 'local counts = {}\nfor _, word in ipairs(words) do\n  counts[word] = (counts[word] or 0) + 1\nend',
            },
            {
                name: 'table.insert / table.remove',
                about: 'Add to or remove from a list by position.',
                code: 'local t = {1, 2, 3}\ntable.insert(t, 4)       -- {1, 2, 3, 4}\ntable.remove(t, 1)       -- {2, 3, 4}',
            },
            {
                name: 'table.concat(t, sep)',
                about: 'Join a list of strings with a separator.',
                code: 'local words = {"hello", "world"}\nprint(table.concat(words, " "))  -- hello world',
            },
            {
                name: 'table.sort(t, compare)',
                about: 'Sort a list in place; the comparator returns true when a should come before b.',
                code: 'local nums = {3, 1, 4, 1, 5}\ntable.sort(nums)\n\n-- descending:\ntable.sort(nums, function(a, b)\n  return a > b\nend)',
            },
        ],
    },
    {
        title: 'Functions',
        items: [
            {
                name: 'return a, b',
                about: 'Return more than one value; the caller unpacks them.',
                code: 'function divide(a, b)\n  return math.floor(a / b), a % b\nend\n\nlocal q, r = divide(17, 5)',
            },
            {
                name: 'function f(...)',
                about: 'Accept any number of arguments with the varargs expression.',
                code: 'function sum(...)\n  local total = 0\n  for _, v in ipairs({...}) do\n    total = total + v\n  end\n  return total\nend',
            },
            {
                name: 'closure',
                about: 'A function that captures a variable from its enclosing scope.',
                code: 'function counter(start)\n  local n = start or 0\n  return function()\n    n = n + 1\n    return n\n  end\nend\n\nlocal next = counter()\nprint(next(), next())  -- 1  2',
            },
            {
                name: 'obj:method()',
                about: 'The colon passes the table as the first argument, called self.',
                code: 'local dog = {name = "Rex"}\nfunction dog:speak()\n  print(self.name .. " says woof!")\nend\n\ndog:speak()',
            },
        ],
    },
    {
        title: 'Strings',
        items: [
            {
                name: 'string.format(fmt, ...)',
                about: 'Build a string with placeholders: %s for strings, %d for integers, %g for numbers.',
                code: 'local s = string.format("%s has %d items", name, count)',
            },
            {
                name: 'string.find(s, pattern)',
                about: 'Find where a pattern first appears; returns start and end positions, or nil.',
                code: 'local i, j = string.find("hello world", "world")\nprint(i, j)  -- 7  11',
            },
            {
                name: 'string.sub(s, i, j)',
                about: 'Extract a piece of a string, from position i to j (both inclusive, 1-based).',
                code: 'local s = "hello"\nprint(string.sub(s, 1, 3))  -- hel',
            },
            {
                name: 'string.gsub(s, pattern, replacement)',
                about: 'Replace every match of a pattern. Returns the new string and the count.',
                code: 'local result = string.gsub("hello world", "o", "0")\nprint(result)  -- hell0 w0rld',
            },
        ],
    },
    {
        title: 'Patterns',
        items: [
            {
                name: '%a %d %s %w %p',
                about: 'Character classes: letters, digits, spaces, word characters, punctuation. Uppercase is their complement.',
                code: '-- %a  letter          %A  not a letter\n-- %d  digit           %D  not a digit\n-- %s  space           %S  not a space\n-- %w  letter or digit  %W  not word\n-- %p  punctuation     %l  lowercase\n-- .   any character   %u  uppercase',
            },
            {
                name: 'string.match(s, pattern)',
                about: 'Extract the first match; parentheses capture parts of it.',
                code: 'local year, month, day =\n  string.match("2024-03-14", "(%d+)-(%d+)-(%d+)")\nprint(year, month, day)  -- 2024  03  14',
            },
            {
                name: 'string.gmatch(s, pattern)',
                about: 'Iterate over every match in a string.',
                code: 'for word in string.gmatch("one two three", "%S+") do\n  print(word)\nend',
            },
            {
                name: 'gsub with a function',
                about: 'Replace each match by calling a function on the capture.',
                code: 'local result = string.gsub("hello", "%a", function(c)\n  return string.upper(c)\nend)\nprint(result)  -- HELLO',
            },
        ],
    },
    {
        title: 'Idioms',
        items: [
            {
                name: '#t',
                about: 'The length of a list or string.',
                code: 'local t = {10, 20, 30}\nprint(#t)         -- 3\nprint(#"hello")   -- 5',
            },
            {
                name: 'local',
                about: 'Always declare variables local: faster and contained to their scope.',
                code: 'local x = 10\nlocal function helper(n)\n  return n * 2\nend',
            },
            {
                name: 'x = x or fallback',
                about: 'Nil coalescing: use x if it exists, otherwise the fallback.',
                code: 'local name = opts and opts.name or "unnamed"',
            },
            {
                name: '.. (concatenation)',
                about: 'Join strings together. Use table.concat for many pieces.',
                code: 'local greeting = "hello" .. " " .. "world"\nprint(greeting)  -- hello world',
            },
        ],
    },
];
