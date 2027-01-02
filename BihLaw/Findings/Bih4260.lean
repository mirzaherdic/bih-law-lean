import BihLaw.Defeasible

/-!
# BIH-4260: a check of an official's declaration, closed to the public until the final decision (Zenica-Doboj law on officials' property čl. 8 st. 10) vs access on request unless an exemption is found case by case (FBiH Zakon o slobodi pristupa informacijama čl. 4, 5)

Formalized in MH-3690.

* Cantonal law (12/26) čl. 8 st. 10: 'Postupak provjere podataka nije dostupan za javnost do trenutka dok Ured donese konačnu odluku po istom.'
* Access law čl. 4: 'Svako fizičko i pravno lice ima pravo pristupa informacijama koje su pod kontrolom javnog organa, a svaki javni organ ima odgovarajuću obavezu da te informacije saopći. Pravo pristupa informacijama može biti ograničeno samo na
  način i pod uvjetima utvrđenim ovim zakonom.' Čl. 3 tač. 1 and 2: 'informacija' is any material with facts or data; a 'javni organ' is among others an 'organ uprave' and a legal person with public powers 'u Federaciji'.
* Čl. 5: 'Tražena informacija bit će utvrđena izuzetom od saopćavanja na osnovu ocjene svakog pojedinačnog slučaja, samo ako nadležni javni organ: 1) utvrdi izuzetak u smislu čl. 6., 7. i 8. … i 2) utvrdi, nakon obavljenog ispitivanja javnog
  interesa …, da saopćavanje informacije nije u javnom interesu.'
* Čl. 6: harm to the prevention of crime (tač. 2) or to decision-making (tač. 3, which 'ne obuhvata činjenične … informacije'). Čl. 7: confidential business interests. Čl. 8: privacy of a third person. Čl. 9 st. 1: disclosure all the same where
  the public interest justifies it. Čl. 11: a written request with a name and address; no reasons may be asked.

Whether an exemption is met and where the public interest lies are open terms: the conflict holds **if** the two findings of čl. 5 are not both made for this information.

**Readings taken, each with its control.** (1) 'Nije dostupan za javnost' closes the check to requests too, not only to publication by the Office: the words have no such limit, and publication has its own article (čl. 22)
(`no_collision_if_only_publication`). (2) The closing is a command with no test of its own; read as a mere starting point that leaves the test of čl. 5 to the Office, nothing collides (`no_collision_if_test_remains`).

**Priority.** Access law čl. 4, second sentence, and čl. 25 st. 3: 'Zakoni koji se usvoje nakon donošenja ovog zakona, a čija svrha nije izmjena ili dopuna ovog zakona, ni na koji način ne mogu ograničiti prava i obaveze utvrđene ovim zakonom.'
Written as `overrides`. In one legal order that would settle the pair; a federal law that puts itself above a cantonal one acts like *lex superior*, so the cantonal closing stands there unlawfully and the defect remains (as in BIH-4041). Read instead
as words by which the cantonal law gives way, the pair is settled (`settled_if_clause_reconciles`). The cantonal law has no clause on the access law: its čl. 28 names only the administrative procedure law, for service and summons.
-/

namespace BihLaw.Findings.Bih4260

/-- A request to the cantonal anti-corruption Office for information it holds on a check of a declaration. -/
structure Request where
  /-- day, `YYYYMMDD` -/
  day : Nat
  /-- the information is on the check itself and the Office holds it -/
  onCheck : Bool
  /-- the Office has made its final decision (čl. 8 st. 10) -/
  decided : Bool
  /-- written, clear, with name and address (access law čl. 11 st. 2) -/
  formal : Bool
  /-- the information touches business secrets of a third party, who has objected (access law čl. 7) -/
  business : Bool
  deriving Repr

/-- What the Office does. -/
inductive Answer where
  | giveToRequester
  | publishOnWeb
  | refuse
  deriving Repr, DecidableEq

def cantonalAct : String := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosilaca javnih funkcija"
def accessAct : String := "Zakon o slobodi pristupa informacijama u Federaciji Bosne i Hercegovine"

def cantonalLaw : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := cantonalAct,
    gazette := "Službene novine Zeničko-dobojskog kantona 12/26", article := "čl. 8 st. 10" }

def accessLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := accessAct, gazette := "Službene novine Federacije BiH 32/01, 48/11", article }

def harm : OpenTerm Request :=
  { term := "osnovano može očekivati izazivanje značajne štete za sljedeće legitimne ciljeve Federacije"
    source := accessLaw "čl. 6"
    decidedBy := "the Office as the competent public organ, under court review"
    why := "an estimate of harm for the single case; the law only names the aims" }

def privacy : OpenTerm Request :=
  { term := "lične interese koji se odnose na privatnost trećeg lica"
    source := accessLaw "čl. 8"
    decidedBy := "the Office as the competent public organ, under court review"
    why := "the law does not say which facts on the holder of a public office are private" }

def notInPublicInterest : OpenTerm Request :=
  { term := "saopćavanje informacije nije u javnom interesu"
    source := accessLaw "čl. 5"
    decidedBy := "the Office as the competent public organ, under court review"
    why := "a weighing of benefit and harm in the single case (čl. 9)" }

/-- Both findings of čl. 5: an exemption of čl. 6, 7 or 8, and no public interest in disclosure. -/
def Exempt (s : Request) : Prop :=
  (harm.Holds s ∨ s.business = true ∨ privacy.Holds s) ∧ notInPublicInterest.Holds s

/-- Cantonal law čl. 8 st. 10 (quoted above). Conditions: information on the check, before the final decision; in force since 6. 6. 2026 (čl. 29). Compliant: nobody of the public gets it. -/
def closed : Norm Request Answer :=
  { source := cantonalLaw
    enacted := 20260606
    scope := fun s => 20260606 ≤ s.day ∧ s.onCheck = true ∧ s.decided = false
    deontic := .duty fun _ c => c = .refuse }

/-- Access law čl. 4 (quoted above). Conditions: information under the Office's control, asked for as čl. 11 says. Exception: čl. 5. Compliant: it is given to whoever asked. `overrides`: čl. 4 and 25 st. 3, on a later law. -/
def access : Norm Request Answer :=
  { source := accessLaw "čl. 4"
    scope := fun s => s.onCheck = true ∧ s.formal = true
    exceptions := [{ source := accessLaw "čl. 5", holds := Exempt }]
    overrides := fun src => src.act = cantonalAct
    deontic := .duty fun _ c => c = .giveToRequester }

theorem unsettled : ¬ Settled closed access ∧ ¬ Settled access closed :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- Every proper request during a check is a case, if the two findings of čl. 5 are not both made. -/
theorem conflict_at (s : Request) (h : closed.scope s) (hf : s.formal = true) (hx : ¬ Exempt s) : GenuineConflictAt closed access s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl h, ⟨⟨h.2.1, hf⟩, ?_⟩, fun c hc => Answer.noConfusion (hc.1.symm.trans hc.2)⟩, unsettled⟩
  intro e he
  cases he with
  | head => exact hx
  | tail _ h => cases h

def witness : Request := { day := 20270510, onCheck := true, decided := false, formal := true, business := false }

/-- The witness in words: in May 2027 a journalist asks the Office in writing whether a full check of a minister's declaration (čl. 8 st. 5, 6) has been opened, and on what day. The Office has made no final decision. The cantonal law closes
the check to the public; the FBiH law has the Office tell the journalist, if it does not find both that telling would do significant harm or touch the minister's privacy, and that it is not in the public interest. No business secret is touched. -/
theorem conflict (h : ¬ ((harm.Holds witness ∨ privacy.Holds witness) ∧ notInPublicInterest.Holds witness)) : GenuineConflict closed access := by
  refine ⟨witness, conflict_at witness ⟨by decide, rfl, rfl⟩ rfl ?_⟩
  intro ⟨he, hp⟩
  rcases he with he | he | he
  · exact h ⟨Or.inl he, hp⟩
  · exact Bool.noConfusion he
  · exact h ⟨Or.inr he, hp⟩

/-! ## Controls -/

/-- Where the Office makes both findings of čl. 5, nothing collides. -/
theorem no_collision_if_exempt (s : Request) (h : Exempt s) : ¬ Collide closed access s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self ..) h

/-- Nor after the final decision. -/
theorem no_collision_after_decision (s : Request) (h : s.decided = true) : ¬ Collide closed access s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.2)

/-- The reading on which čl. 8 st. 10 only keeps the Office from publishing the check. -/
def notPublished : Norm Request Answer := { closed with deontic := .duty fun _ c => c ≠ .publishOnWeb }

theorem no_collision_if_only_publication (s : Request) : ¬ Collide notPublished access s :=
  fun h => h.2.2 .giveToRequester ⟨fun e => Answer.noConfusion e, rfl⟩

/-- The reading on which čl. 8 st. 10 leaves the test of čl. 5 to the Office: closed only where the information is exempt. -/
def closedIfExempt : Norm Request Answer := { closed with scope := fun s => closed.scope s ∧ Exempt s }

theorem no_collision_if_test_remains (s : Request) : ¬ Collide closedIfExempt access s :=
  fun h => h.2.1.2 _ (List.mem_cons_self ..) h.1.1.2

/-- The reading on which čl. 4 and 25 st. 3 of the access law also say how the cantonal law is meant: it gives way. -/
def closedUnlessAccessLaw : Norm Request Answer := { closed with yields := fun src => src.act = accessAct }

/-- Then the pair is settled for the access law. -/
theorem settled_if_clause_reconciles : Settled access closedUnlessAccessLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Jurisdiction.noConfusion h.1
  | posterior => exact Jurisdiction.noConfusion h.1
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact Jurisdiction.noConfusion h
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih4260
