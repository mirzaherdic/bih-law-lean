import BihLaw.Defeasible

/-!
# BIH-1902: loss of a travel certificate reported by a foreigner without lawful residence: a certificate of the report is issued (state Zakon o strancima čl. 45 st. 4) vs only once the lawfulness of the residence is established (rulebook 65/16 čl. 8 st. 1)

Proved in MH-1392. State Zakon o strancima (ZS; Službeni glasnik BiH 88/15, 34/21, 63/23), Pravilnik o putnom listu za stranca (65/16, in force 10. 9. 2016).

* ZS čl. 45 st. 3, 4: the foreigner reports the 'gubitak, uništenje ili drugačiji nestanak putne isprave za stranca' to the Service or the police; 'Organ kojem je
  prijavljena činjenica iz stava (3) ovog člana izdaje strancu potvrdu o prijavi gubitka …'. Čl. 41 tač. b: the putni list is such a travel document. Čl. 43
  st. 1 tač. e: it is issued to a foreigner 'koji je u postupku prisilnog udaljenja iz BiH'; čl. 106 st. 4 speaks of the 'nezakonitog boravka' that leads there.
* Rulebook čl. 7 st. 1, 3: the loss of the putni list is reported on Obrazac 2. Čl. 8 (heading: 'Potvrda o prijavi gubitka … putnog lista') st. 1: 'Nadležna
  organizaciona jedinica Službe, nakon što utvrdi identitet stranca, zakonitost njegovog boravka i istinitost navoda, izdat će strancu "Potvrdu o prijavi gubitka
  …"' (Obrazac 3).

**The readings it rests on.**
1. *The three findings are conditions.* One verb governs all three objects: 'utvrdi' identity, lawfulness and truth. Nobody would read the certificate as due once the
   statements are found untrue, so the lawfulness must be found too. Read as a mere check of whether the residence is lawful (ZS čl. 8 st. 9 uses 'utvrđivanja
   zakonitosti boravka' in that neutral sense), the rule would not clash with the law (`no_clash_if_only_checked`).
2. *It covers the putni list.* The headings of čl. 7 and 8 and čl. 7 st. 1 say so, though st. 2 describes a use of the certificate that fits a foreign passport ('zamjenjuje
   stranu putnu ispravu'). If the condition were meant for foreign passports only, the pair would not meet (`no_clash_if_foreign_passports_only`).
3. *It is the certificate of the law.* Both call it the certificate of the report of the loss; the rulebook knows no second one of the Service.

ZS čl. 46 st. 2 lets the ministry regulate the documents, the procedure of issue and technical questions of the putni list, not add a condition to čl. 45 st. 4.
-/

namespace BihLaw.Findings.Bih1902

open BihLaw

/-- The document whose loss is reported. -/
inductive Document where
  /-- travel document for stateless persons (ZS čl. 41 tač. a) -/
  | statelessDocument
  /-- putni list za stranca (ZS čl. 41 tač. b) -/
  | putniList
  /-- a passport of another state: no 'putna isprava za stranca' -/
  | foreignPassport
  deriving DecidableEq, Repr

/-- A foreigner's report of a loss, made to the Service. -/
structure Report where
  document : Document
  identityEstablished : Bool
  /-- 'istinitost navoda' -/
  statementsTrue : Bool
  /-- 'zakonitost njegovog boravka' -/
  residenceLawful : Bool
  deriving DecidableEq, Repr

/-- Whether the Service issues the certificate of the report. -/
structure Handling where
  certificateIssued : Bool
  deriving DecidableEq, Repr

/-- ZS čl. 45 st. 4 with st. 3 and čl. 41 (quoted above). Condition: the lost document is a travel document for foreigners. The body the report was made to
issues the certificate. -/
def law : Norm Report Handling :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o strancima", gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23",
        article := "čl. 45 st. 4" }
    enacted := 20151125
    scope := fun r => r.document = .putniList ∨ r.document = .statelessDocument
    deontic := .duty fun _ h => h.certificateIssued = true }

/-- Rulebook čl. 8 st. 1 with čl. 7 (quoted above). Condition: the report concerns a putni list, or a foreign passport (čl. 7 st. 2, čl. 8 st. 2). The certificate is
issued when identity, lawful residence and the truth of the statements are established, and only then. -/
def rulebook : Norm Report Handling :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o putnom listu za stranca", gazette := "Službeni glasnik BiH 65/16",
        article := "čl. 8 st. 1" }
    enacted := 20160910
    scope := fun r => r.document = .putniList ∨ r.document = .foreignPassport
    deontic := .duty fun r h =>
      h.certificateIssued = (r.identityEstablished && r.residenceLawful && r.statementsTrue) }

/-- A foreigner in removal proceedings whose residence is not lawful, with established identity, truthfully reports the loss of the putni list. -/
def witness : Report := ⟨.putniList, true, true, false⟩

/-- Witness: `witness`, a holder under ZS čl. 43 st. 1 tač. e. The law has the Service issue the certificate; under the rulebook it may not, since the lawfulness of the
residence cannot be established. -/
theorem conflict : GenuineConflict law rulebook :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by simp [law, rulebook]) (fun h => h) (fun h => h)⟩

/-- Control: the lawfulness of the residence alone makes the clash. A true report by an identified foreigner whose residence is lawful is handled alike. -/
theorem no_clash_when_lawful (d : Document) : ¬ Collide law rulebook ⟨d, true, true, true⟩ :=
  fun ⟨_, _, h⟩ => h ⟨true⟩ ⟨rfl, rfl⟩

/-- A reading **not** taken: the Service only checks whether the residence is lawful, and issues the certificate whatever it finds on that point. -/
def rulebookOnlyChecks : Norm Report Handling :=
  { rulebook with deontic := .duty fun r h => h.certificateIssued = (r.identityEstablished && r.statementsTrue) }

theorem no_clash_if_only_checked : ¬ Collide law rulebookOnlyChecks witness :=
  fun ⟨_, _, h⟩ => h ⟨true⟩ ⟨rfl, rfl⟩

/-- A reading **not** taken: čl. 8 st. 1 concerns foreign passports only. -/
def rulebookForeignPassports : Norm Report Handling :=
  { rulebook with scope := fun r => r.document = .foreignPassport }

theorem no_clash_if_foreign_passports_only (r : Report) : ¬ Collide law rulebookForeignPassports r := by
  intro ⟨hl, hr, _⟩
  have h1 : r.document = .putniList ∨ r.document = .statelessDocument := hl.1
  have h2 : r.document = .foreignPassport := hr.1
  rw [h2] at h1
  rcases h1 with h | h <;> cases h

end BihLaw.Findings.Bih1902
