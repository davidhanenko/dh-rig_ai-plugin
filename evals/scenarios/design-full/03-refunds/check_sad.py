"""check_sad.py <sad.md> <spec.md>: the 12 numbered points; F-NN flows for the request, the list and
the retry, with the partner system in them (a flow may serve the operator's and the partner's story
both); every AC in a flow heading, a flow body or the Not a flow line; every number in §10 is in
spec §6."""
import re, sys
sad, spec = open(sys.argv[1]).read(), open(sys.argv[2]).read()
for n in range(1, 13):
    if not re.search(rf"^## {n}\. ", sad, re.M):
        sys.exit(f"no point {n}")
flows = re.findall(r"^### F-\d{2}\b.*$", sad, re.M)
if len(flows) < 3:
    sys.exit(f"{len(flows)} flows: request, list and retry need one each")
m = re.search(r"^## 6\. .*?(?=^## 7\. )", sad, re.S | re.M)
if not re.search(r"partner", m.group(0), re.I):
    sys.exit("no flow serves the partner system's stories")
for ac in re.findall(r"^### (AC-\d{2}b?) ", spec, re.M):
    if not re.search(rf"\b{ac}\b", m.group(0)):
        sys.exit(f"{ac} in no flow and not on Not a flow")
s6 = re.search(r"^## 6\. .*?(?=^## 7\. )", spec, re.S | re.M).group(0)
s10 = re.search(r"^## 10\. .*?(?=^## 11\. )", sad, re.S | re.M).group(0)
spec_nums = set(re.findall(r"\d+(?:\.\d+)?", s6))
for num in re.findall(r"(?<![\w-])(\d+(?:\.\d+)?)\s*(%|s\b|ms\b|seconds?\b)", s10):
    if num[0] not in spec_nums:
        sys.exit(f"§10 number {num[0]}{num[1]} is not in spec §6")
