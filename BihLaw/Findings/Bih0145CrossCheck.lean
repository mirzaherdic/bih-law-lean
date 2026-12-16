import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0145, cross-check (MH-373)

Second formalization, written without reading `BihLaw.Findings.Bih0145` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-373 and the text in
`corpus/state/zakon-o-javnim-nabavkama/` (39/14 with 59/22 and 50/24 applied by the project, not an
official consolidation; see its `meta.json`).

**The texts** (Zakon o javnim nabavkama, Službeni glasnik BiH 39/14, 59/22, 50/24), čl. 100:

* st. 2: "Ako ugovorni organ utvrdi da je žalba neblagovremena, nedopuštena neuredna i izjavljena od
  neovlaštenog lica, od lica koje nema aktivnu legitimaciju, odbacit će je zaključkom. Protiv ovog
  zaključka žalilac ima mogućnost podnošenja žalbe URŽ-u …"
* st. 3: "Ako u roku za izjavljivanje žalbe nije dostavljen dokaz iz člana 105. stav (1) tačka i) ovog
  zakona o plaćenoj naknadi …, ugovorni organ odbacit će žalbu kao neurednu bez pozivanja žalioca na
  dopunu ili ispravak. Na ovaj zaključak ugovornog organa žalilac nema pravo žalbe URŽ-u i on je
  konačan. Protiv ovog zaključka žalilac može pokrenuti upravni spor pred Sudom Bosne i Hercegovine …"
* st. 4: "Ako je žalba blagovremena, dopuštena uredna i izjavljena od ovlaštenog lica …, ugovorni
  organ, razmatrajući žalbu, može utvrditi da je ona djelimično ili u cijelosti osnovana i svojim
  rješenjem ispraviti radnju, preduzeti činjenje, izmijeniti i/ili dopuniti tendersku dokumentaciju ili
  može postojeću odluku ili rješenje staviti van snage i zamijeniti je drugom odlukom ili rješenjem, ili
  poništiti postupak javne nabavke …"
* st. 5: "Protiv rješenja ugovornog organa iz stava (3) ovog člana može se izjaviti žalba URŽ-u, putem
  ugovornog organa, u roku od deset dana od dana prijema rješenja. …"
* st. 6: for an admissible appeal the authority finds wholly unfounded, it "neće donositi odluku o
  tome" and forwards the appeal to the URŽ (no act of the authority at all).

**The dead rule.** st. 5's condition has two parts joined in one noun phrase: the act is a *rješenje*
of the contracting authority, and it is the one *iz stava (3)*, issued under st. 3. st. 3 issues one
kind of act only: the rejection of an appeal without proof of the paid fee, which its own second
and third sentences call a *zaključak* ("Na ovaj zaključak", "Protiv ovog zaključka"). So no act of the
authority under čl. 100 is both a rješenje and one under st. 3 (`defect`).

**Readings.**

* *The form of the st. 3 act.* The first sentence of st. 3 says only "odbacit će žalbu"; the form is
  given by the next sentences, which refer back to that rejection as "ovaj zaključak". The situation
  type therefore admits only a zaključak under st. 3 (`Decision.st3_form`), as it admits only a
  zaključak under st. 2 ("odbacit će je zaključkom"). An authority that wrongly heads such a
  rejection "rješenje" issues, in law, the act st. 3 provides for: the form of an act is the one the
  law prescribes for its content, so it is still the st. 3 zaključak, which st. 3 itself makes final
  and closed to an appeal to the URŽ. Read otherwise (the label decides), st. 5 would apply to a
  mislabelled act only, and would then contradict st. 3's "nema pravo žalbe URŽ-u"; that reading is
  not taken.
* *'iz stava (3)' is read as written.* `meta.json` notes that 50/24 inserted a paragraph and so turned
  the former st. 3 (the upholding rješenje, now st. 4) into st. 4 without changing st. 5. That is why
  the rule is dead; what was meant (st. 4) is a reading the defect does not rest on. The repaired
  rule ("iz stava (4)") is live (`repaired_live`).
* *The other conditions* ("ugovornog organa", the ten-day time limit, "putem ugovornog organa") are
  either met by every act in the situation type (all are the authority's acts under čl. 100) or are
  what the permission allows; none is needed to kill the rule.
* *st. 5 as a permission.* "može se izjaviti žalba URŽ-u" allows the appellant an appeal; the
  second sentence (forwarding by the authority) is a duty that follows the appeal and does not change
  the condition. `DeadRule` is about the condition only.
-/

namespace BihLaw.Findings.Bih0145CrossCheck

open BihLaw

/-- The paragraph of čl. 100 an act of the contracting authority is issued under. `other` stands for
any act outside st. 2–4 (st. 1 and st. 6 issue no act). -/
inductive Paragraph where
  | st2
  | st3
  | st4
  | other
  deriving DecidableEq, Repr

/-- The form of the authority's act: rješenje, zaključak, or odluka (st. 4 also names a replacing
"odluka"). -/
inductive Form where
  | rjesenje
  | zakljucak
  | odluka
  deriving DecidableEq, Repr

/-- An act of the contracting authority in the appeal procedure under čl. 100, with the form the
law prescribes for it:

* st. 2: "odbacit će je zaključkom";
* st. 3: "Na ovaj zaključak … Protiv ovog zaključka";
* st. 4: "svojim rješenjem … zamijeniti je drugom odlukom ili rješenjem" (rješenje or odluka). -/
structure Decision where
  basis : Paragraph
  form : Form
  st2_form : basis = .st2 → form = .zakljucak
  st3_form : basis = .st3 → form = .zakljucak
  st4_form : basis = .st4 → form = .rjesenje ∨ form = .odluka

/-- What st. 5 allows: an appeal to the URŽ, lodged through the contracting authority, on a day
counted from receipt of the act. -/
structure Appeal where
  toURZ : Bool
  throughAuthority : Bool
  daysAfterReceipt : Nat

def zjn (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

/-- čl. 100 st. 5: "Protiv rješenja ugovornog organa iz stava (3) ovog člana može se izjaviti žalba
URŽ-u, putem ugovornog organa, u roku od deset dana od dana prijema rješenja." Conditions: the act is
a rješenje (`form = .rjesenje`) and it is the act under st. 3 (`basis = .st3`); every `Decision` is
the contracting authority's. -/
def appealSt5 : Norm Decision Appeal :=
  { source := zjn "čl. 100 st. 5"
    scope := fun d => d.form = .rjesenje ∧ d.basis = .st3
    deontic := .permission fun _ a =>
      a.toURZ = true ∧ a.throughAuthority = true ∧ a.daysAfterReceipt ≤ 10 }

/-- No act of the contracting authority is a rješenje issued under st. 3: st. 3 issues a zaključak
only. -/
theorem defect : DeadRule appealSt5 := by
  intro d ⟨hform, hbasis⟩
  have h := d.st3_form hbasis
  rw [hform] at h
  cases h

/-- The repaired st. 5, citing st. 4 (the upholding rješenje, numbered st. 3 before 50/24). -/
def appealRepaired : Norm Decision Appeal :=
  { appealSt5 with scope := fun d => d.form = .rjesenje ∧ d.basis = .st4 }

/-- A rješenje under st. 4 meets the repaired condition: the repaired rule is live. -/
theorem repaired_live : ¬ DeadRule appealRepaired :=
  not_deadRule_of_scope
    (s := ⟨.st4, .rjesenje, (fun h => by cases h), (fun h => by cases h), fun _ => Or.inl rfl⟩)
    ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0145CrossCheck
