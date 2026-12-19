"""Tests of the competitive-intelligence monitor (MH-661). Fictional data, no network."""

import copy
import json
import sys
import unittest
import urllib.parse
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import monitor  # noqa: E402

CFG = json.loads((Path(__file__).resolve().parent / "config.json").read_text(encoding="utf-8"))
CFG["lexifina"]["watch"] = [
    {"repo": "lexifina/lean-us-law", "path": "Logic", "why": "methodology"},
    {"repo": "lexifina/bosnia-federation-law", "why": "BiH: FBiH law", "bih": True},
]
CFG["github_search"]["bih_queries"] = ["bosnia law"]
CFG["github_search"]["lean_queries"] = ["law language:Lean"]


def repo(name, desc="", created="2026-12-01T00:00:00Z"):
    return {"name": name, "description": desc, "created_at": created,
            "html_url": f"https://github.com/lexifina/{name}"}


def commit(sha, msg):
    return {"sha": sha, "commit": {"message": msg}}


def entry(eid, title, jurisdiction, url=None, techniques=(), **extra):
    e = {"id": eid, "kind": "project", "title": title, "jurisdiction": jurisdiction,
         "techniques": [{"id": t, "evidence": "README"} for t in techniques],
         "last_checked": "2026-12-18", "approach": {"route": "B", "bommarito_level": "L3"}}
    if url:
        e["repo"] = {"url": url, "licence": "MIT", "stars": 1, "commits": 10, "stats_checked": "2026-12-18"}
    e.update(extra)
    return e


def gh(full, desc, language="Lean", stars=0, fork=False):
    return {"full_name": full, "description": desc, "language": language, "stargazers_count": stars,
            "fork": fork, "created_at": "2026-12-18T00:00:00Z", "html_url": f"https://github.com/{full}",
            "topics": []}


def world():
    return {
        "org": [repo("bosnia-federation-law", "Federation of Bosnia and Herzegovina: law history"),
                repo("lean-us-law", "US law in Lean 4"), repo("france-law", "France: law history")],
        "commits": {"lexifina/lean-us-law": [commit("a1", "Logical errors in Lean")],
                    "lexifina/bosnia-federation-law": [commit("b1", "Zakon o porezu 1/26")]},
        "log": {"updated": "2026-12-18",
                "techniques": [{"id": "conflicts", "family": "Reasoning", "name": "Conflicts", "what": "x"}],
                "entries": [
                    entry("bosnia-bih-law-lean-herdic", "BiH contradictions", "Bosnia and Herzegovina",
                          "https://github.com/mirzaherdic/bih-law-lean", ["conflicts"],
                          audit={"faults_proved": 10, "basis": "commit 1"}),
                    entry("lexifina-us-law", "Lexifina US", "United States", "https://github.com/lexifina/lean-us-law",
                          ["ref-resolve"]),
                    entry("japan-x", "Japan laws", "Japan", "https://github.com/jp/x", ["ref-resolve"]),
                    entry("sarajevo-y", "Sarajevo canton rules", "Bosnia and Herzegovina (Sarajevo Canton)",
                          "https://github.com/sa/y"),
                ]},
        "spotted": {"repos": [{"name": "zz/lean-za-law", "url": "https://github.com/zz/lean-za-law",
                               "description": "South African act in Lean", "created": "2026-12-18",
                               "language": "Lean"}]},
        "search": {"bosnia law": [gh("rag/bih-laws", "RAG over the laws of Bosnia and Herzegovina", "Python"),
                                  gh("tour/brcko-bus", "Brcko bus timetable", "HTML")],
                   "law language:Lean": [gh("phys/inverse-square", "Inverse-square law of gravity"),
                                         gh("pl/lean-polish-law", "Polish civil code in Lean 4", stars=3),
                                         gh("mirzaherdic/bih-law-lean", "this project, legal")]},
    }


class FakeFetcher(monitor.Fetcher):
    def __init__(self, w, fail=()):
        super().__init__(None, search_pause=0)
        self.w = w
        self.fail = set(fail)
        self.urls = []

    def get(self, url):
        self.urls.append(url)
        u = urllib.parse.urlparse(url)
        q = urllib.parse.parse_qs(u.query)
        for f in self.fail:
            if f in url:
                raise RuntimeError("boom")
        if u.path == "/orgs/lexifina/repos":
            return copy.deepcopy(self.w["org"]), None
        if u.path.endswith("/commits"):
            r = u.path[len("/repos/"):-len("/commits")]
            return copy.deepcopy(self.w["commits"].get(r, [])), None
        if u.path.endswith("log.json"):
            return copy.deepcopy(self.w["log"]), None
        if u.path.endswith("spotted.json"):
            return copy.deepcopy(self.w["spotted"]), None
        if u.path == "/search/repositories":
            query = q["q"][0].split(" created:")[0]
            return {"items": copy.deepcopy(self.w["search"].get(query, []))}, None
        raise AssertionError(url)


def texts(items, section=None):
    return [i["text"] for i in items if section is None or i["section"] == section]


class MonitorTest(unittest.TestCase):
    def baseline(self, w=None):
        w = w or world()
        items, state, _ = monitor.run(FakeFetcher(w), CFG, {}, "2026-12-18")
        return w, items, state

    def test_baseline_reports_only_bih_landscape_then_nothing(self):
        w, items, state = self.baseline()
        self.assertTrue(items)
        self.assertEqual({i["section"] for i in items}, {"bih"})
        joined = "\n".join(texts(items))
        self.assertIn("lexifina/bosnia-federation-law", joined)
        self.assertIn("Sarajevo canton rules", joined)
        self.assertIn("rag/bih-laws", joined)
        self.assertNotIn("brcko-bus", joined)  # BiH place, not law
        self.assertNotIn("BiH contradictions", joined)  # this project itself
        self.assertIn("baseline", monitor.render(items, "2026-12-18", CFG))
        again, state2, info = monitor.run(FakeFetcher(w), CFG, state, "2026-12-19")
        self.assertEqual(again, [])
        self.assertEqual(monitor.render(again, "2026-12-19", CFG), "")
        self.assertTrue(all(v.startswith("ok") for v in info.values()))

    def test_changes_are_reported_in_their_sections(self):
        w, _, state = self.baseline()
        w["org"] += [repo("lean-fr-law", "France in Lean 4"), repo("bosnia-sarajevo-canton-law", "Sarajevo Canton"),
                     repo("chad-ocr-queue", "Chad: scanned law"), repo("peru-law", "Peru: law history")]
        w["commits"]["lexifina/lean-us-law"].insert(0, commit("a2", "Kernel: add Grid lemma\n\nlong body"))
        w["commits"]["lexifina/bosnia-federation-law"][0:0] = [commit("b3", "Zakon 3/26"), commit("b2", "Zakon 2/26")]
        log = w["log"]
        log["entries"].append(entry("peru-z", "Peru codes in Lean", "Peru (federal)", "https://github.com/pe/z",
                                    ["ref-resolve"]))
        log["entries"].append(entry("japan-w", "More Japanese law", "Japan", "https://github.com/jp/w"))
        log["techniques"].append({"id": "open-texture", "family": "Reasoning", "name": "Open terms", "what": "y"})
        own = log["entries"][0]
        own["audit"] = {"faults_proved": 12, "basis": "commit 2"}
        log["entries"][2]["techniques"].append({"id": "versions", "evidence": "code"})
        w["spotted"]["repos"].append({"name": "kk/lean-kenya-law", "url": "https://github.com/kk/lean-kenya-law",
                                      "description": "Kenyan statute", "created": "2026-12-19", "language": "Lean"})
        w["search"]["law language:Lean"].append(gh("kk/lean-kenya-law", "Kenyan statute in Lean"))
        w["search"]["law language:Lean"].append(gh("de/lean-gesetz", "Gesetz in Lean", stars=5))
        items, _, _ = monitor.run(FakeFetcher(w), CFG, state, "2026-12-19")
        bih, new, method = (texts(items, s) for s in ("bih", "new", "method"))

        self.assertTrue(any("New Lexifina BiH repository" in t and "sarajevo-canton" in t for t in bih))
        self.assertTrue(any("bosnia-federation-law" in t and "2 new commit(s)" in t and "Zakon 3/26" in t
                            for t in bih))
        self.assertTrue(any(t.startswith("This project's own entry") and "faults_proved 10 → 12" in t for t in bih))
        self.assertTrue(any("New Lexifina Lean formalisation" in t and "lean-fr-law" in t for t in new))
        self.assertTrue(any("peru-law" in t for t in new))
        self.assertTrue(any("1 repositories of scanned law waiting for OCR: chad-ocr-queue" in t for t in new))
        self.assertTrue(any("**new country** Peru" in t for t in new))
        self.assertTrue(any("More Japanese law" in t and "new country" not in t for t in new))
        self.assertEqual(sum("kk/lean-kenya-law" in t for t in items_text(items)), 1)  # spotted and search: once
        self.assertTrue(any("de/lean-gesetz" in t for t in new))
        self.assertFalse(any("inverse-square" in t for t in items_text(items)))
        self.assertFalse(any("mirzaherdic/bih-law-lean" in t and "New on GitHub" in t for t in items_text(items)))
        self.assertTrue(any("lean-us-law/Logic" in t and "1 new commit(s)" in t and "Kernel: add Grid lemma" in t
                            and "long body" not in t for t in method))
        self.assertTrue(any("Japan laws" in t and "+versions" in t for t in method))
        self.assertTrue(any("`open-texture`" in t for t in method))
        report = monitor.render(items, "2026-12-19", CFG)
        self.assertLess(report.index("### BiH"), report.index("### New countries"))
        self.assertLess(report.index("### New countries"), report.index("### Methodology"))
        self.assertNotIn("baseline", report)

    def test_counters_dates_and_basis_alone_are_not_reported(self):
        w, _, state = self.baseline()
        for e in w["log"]["entries"]:
            e["last_checked"] = "2026-12-19"
            e["repo"]["stars"] += 5
            e["repo"]["commits"] += 7
        w["log"]["entries"][0]["audit"]["basis"] = "commit 99"
        w["log"]["updated"] = "2026-12-19"
        items, _, _ = monitor.run(FakeFetcher(w), CFG, state, "2026-12-19")
        self.assertEqual(items, [])

    def test_unfollowed_entry_change_without_techniques_is_quiet(self):
        w, _, state = self.baseline()
        w["log"]["entries"][2]["legal_domain"] = "Tax"
        items, _, _ = monitor.run(FakeFetcher(w), CFG, state, "2026-12-19")
        self.assertEqual(items, [])
        w2, _, state2 = self.baseline()
        w2["log"]["entries"][1]["legal_domain"] = "Tax"  # lexifina-us-law is followed
        items, _, _ = monitor.run(FakeFetcher(w2), CFG, state2, "2026-12-19")
        self.assertEqual(len(items), 1)
        self.assertIn("legal_domain", items[0]["text"])
        self.assertEqual(items[0]["section"], "method")

    def test_failing_source_keeps_state_and_is_reported_on_second_failure(self):
        w, _, state = self.baseline()
        w["org"].append(repo("lean-fr-law", "France in Lean 4"))
        items, s1, info = monitor.run(FakeFetcher(w, fail=["/orgs/"]), CFG, state, "2026-12-19")
        self.assertTrue(info["lexifina"].startswith("failed"))
        self.assertEqual(items, [])
        self.assertEqual(s1["lexifina"], state["lexifina"])
        items, s2, _ = monitor.run(FakeFetcher(w, fail=["/orgs/"]), CFG, s1, "2026-12-20")
        self.assertEqual(texts(items, "problems")[0][:28], "Source `lexifina` failed 2 r")
        items, s3, _ = monitor.run(FakeFetcher(w), CFG, s2, "2026-12-21")
        self.assertTrue(any("lean-fr-law" in t for t in texts(items)))  # caught up, nothing lost
        self.assertEqual(s3["failures"]["lexifina"], 0)

    def test_source_added_later_gets_its_own_baseline(self):
        w, _, state = self.baseline()
        del state["github_search"]
        items, _, info = monitor.run(FakeFetcher(w), CFG, state, "2026-12-19")
        self.assertTrue(info["github_search"].startswith("baseline"))
        self.assertEqual(items, [])  # its BiH result was already seen through the first baseline

    def test_clean_defuses_mentions_html_and_links(self):
        s = monitor.clean("hi @owner <b>x</b> [a](http://e)\n  next " + "y" * 300)
        self.assertNotIn("@owner", s)
        self.assertNotIn("<b>", s)
        self.assertNotIn("](", s)
        self.assertNotIn("\n", s)
        self.assertLessEqual(len(s), 200)

    def test_repo_key(self):
        self.assertEqual(monitor.repo_key("https://github.com/Owner/Repo.git"), "owner/repo")
        self.assertEqual(monitor.repo_key("https://github.com/o/r/tree/main/x"), "o/r")
        self.assertEqual(monitor.repo_key("o/r"), "o/r")
        self.assertIsNone(monitor.repo_key("https://gitlab.com/o/r"))
        self.assertIsNone(monitor.repo_key(""))

    def test_jurisdiction_key(self):
        self.assertEqual(monitor.jurisdiction_key("Brazil (federal)"), "brazil")
        self.assertEqual(monitor.jurisdiction_key("Canada – Ontario"), "canada")
        self.assertEqual(monitor.jurisdiction_key("Japan"), "japan")


def items_text(items):
    return [i["text"] for i in items]


if __name__ == "__main__":
    unittest.main()
