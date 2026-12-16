#!/bin/sh
# Ensure the last of repeated touch options wins

# Copyright (C) 2026 Free Software Foundation, Inc.

# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.

# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.

# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

. "${srcdir=.}/tests/init.sh"; path_prepend_ ./src
print_ver_ touch

TZ=UTC0
export TZ

touch -d @7 ref || framework_failure_

# Each line is: OPTIONS : EXPECTED_ATIME EXPECTED_MTIME
while IFS=: read opts times; do
  touch -d @5 f || framework_failure_
  touch $opts f > out 2>&1 || fail=1
  compare /dev/null out || fail=1
  echo $times > exp || framework_failure_
  stat -c '%X %Y' f > out || framework_failure_
  compare exp out || fail=1
done <<\EOF
-d @6 -d @7 : 7 7
-d bogus --date=@7 : 7 7
-t 197001010000.06 -t 197001010000.07 : 7 7
-r missing -r ref : 7 7
-a -a -d @7 : 7 5
-m -m -d @7 : 5 7
--time=atime --time=access -d @7 : 7 5
--time=atime --time=mtime -d @7 : 7 7
-c -c -d @7 : 7 7
EOF

Exit $fail
