import BihLaw.Defeasible

/-!
# BIH-1939, cross-check (MH-1747)

Second formalization, written without reading `BihLaw.Findings.Bih1939` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1747 and the text in `corpus/`.

**The rulebook** (85/16). Čl. 9 st. 4: "Izuzetno, ako roditelji/roditelj djeteta nemaju državljanstvo ili je nepoznatog
državljanstva, a dijete je rođeno na teritoriji Federacije, prijavu (zahtjev) za upis državljanstva u matičnu knjigu rođenih
podnose roditelji/roditelj djeteta matičnoj službi općine i grada po mjestu rođenja djeteta". It is an exception to st. 2 of
the same article, which for the children of čl. 13 st. 3 of the registers law follows that law.

**The registers law** (Zakon o matičnim knjigama, 37/12, 80/14). Čl. 13 st. 3: children of foreign citizens whose status the
law on foreigners governs and of refugees, born in the Federation, "kao i djeca drugih stranaca koji borave u Bosni i Hercegovini
upisuju se u matičnu knjigu rođenih prema prijavljenom mjestu prebivališta, a ako nemaju prijavljeno prebivalište, onda prema
prijavljenom mjestu boravišta, a ako nemaju prijavljeno ni boravište niti prebivalište, … prema mjestu rođenja djeteta". A
person without citizenship is a 'stranac': the state Zakon o strancima čl. 6 st. 1 tač. a and b ("stranac je lice koje nije državljanin BiH";
"lice bez državljanstva je stranac kojeg nijedna država … ne smatra svojim državljaninom").

**The citizenship law** (34/16). Čl. 30 st. 1: the service decides applications to enter citizenship under čl. 5, 6 and 7 in
the register of births; "Lica koja žive na teritoriji Federacije zahtjev podnose matičnoj službi općine i grada koja vodi matičnu
knjigu rođenih tih lica u skladu s propisima o matičnim knjigama." So the place of the application is the place of the register,
which čl. 13 st. 3 fixes. A child born in the Federation of parents without citizenship acquires its citizenship by čl. 6 st. 1.

**Priority.** A bylaw against two laws. 'Izuzetno' is an exception to st. 2 of the rulebook's own article, not to a law.
-/

namespace BihLaw.Findings.Bih1939CrossCheck

open BihLaw

/-- The birth of a child whose parents live together; municipalities (općine and gradovi) of the Federation are numbered. -/
structure Situation where
  bornInFederation : Bool
  /-- the parents have no citizenship (persons without citizenship) -/
  parentsWithoutCitizenship : Bool
  /-- they stay in BiH (registers law čl. 13 st. 3, 'koji borave u Bosni i Hercegovini') -/
  parentsStayInBiH : Bool
  /-- they live in the Federation (citizenship law čl. 30 st. 1, second sentence) -/
  livesInFederation : Bool
  /-- municipality of birth -/
  birthplace : Nat
  /-- municipality of the parents' registered residence (prebivalište), if any -/
  residence : Option Nat
  /-- municipality of the parents' registered stay (boravište), if any -/
  stay : Option Nat
  deriving DecidableEq, Repr

/-- Where the birth is entered and where the application to enter the child's citizenship is filed. -/
structure Conduct where
  birthEnteredIn : Nat
  citizenshipFiledIn : Nat
  deriving DecidableEq, Repr

/-- Registers law čl. 13 st. 3: residence, else stay, else the place of birth. -/
def registerOffice (s : Situation) : Nat :=
  match s.residence, s.stay with
  | some r, _ => r
  | none, some b => b
  | none, none => s.birthplace

/-- Registers law čl. 13 st. 3, for the children of persons without citizenship, who are 'drugi stranci koji borave u BiH'. -/
def registersLaw : Duty Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o matičnim knjigama"
      gazette := "Službene novine Federacije BiH 37/12, 80/14"
      article := "čl. 13 st. 3" }
  applies s := s.bornInFederation = true ∧ s.parentsWithoutCitizenship = true ∧ s.parentsStayInBiH = true
  compliant s c := c.birthEnteredIn = registerOffice s

/-- Citizenship law čl. 30 st. 1 with registers law čl. 13 st. 3: those who live in the Federation file the application with the
service that keeps the child's register of births by the registers law. -/
def citizenshipLaw : Duty Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 34/16"
      article := "čl. 30 st. 1" }
  applies s := s.bornInFederation = true ∧ s.parentsWithoutCitizenship = true ∧ s.parentsStayInBiH = true ∧
    s.livesInFederation = true
  compliant s c := c.citizenshipFiledIn = registerOffice s

/-- Rulebook čl. 9 st. 4: filed with the service of the place of birth. The entry is made in the register of births itself
('za upis državljanstva u matičnu knjigu rođenih'), so in the service that keeps it. -/
def rulebook : Duty Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana"
      gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25"
      article := "čl. 9 st. 4" }
  applies s := s.bornInFederation = true ∧ s.parentsWithoutCitizenship = true
  compliant s c := c.citizenshipFiledIn = s.birthplace ∧ c.birthEnteredIn = c.citizenshipFiledIn

def registersNorm : Norm Situation Conduct := { registersLaw.toNorm with enacted := 20120511 }
def citizenshipNorm : Norm Situation Conduct := { citizenshipLaw.toNorm with enacted := 20160505 }
def rulebookNorm : Norm Situation Conduct := { rulebook.toNorm with enacted := 20161029 }

/-- Born in municipality 1; the parents' registered residence is in municipality 2. -/
def witness : Situation :=
  { bornInFederation := true, parentsWithoutCitizenship := true, parentsStayInBiH := true, livesInFederation := true
    birthplace := 1, residence := some 2, stay := none }

/-- Parents without citizenship, with registered residence in Kakanj, have a child in the hospital in Zenica. The rulebook sends
their application for the child's citizenship to Zenica; the citizenship law sends it to the service that keeps the child's
register of births, which by čl. 13 st. 3 of the registers law is Kakanj. This pair needs no assumption on where the entry is made. -/
theorem conflict_citizenship_law : GenuineConflict rulebookNorm citizenshipNorm := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [rulebookNorm, Duty.toNorm, rulebook, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [citizenshipNorm, Duty.toNorm, citizenshipLaw, witness])
  · intro c ⟨hr, hl⟩
    have h : (1 : Nat) = 2 := hr.1.symm.trans hl
    cases h

/-- The same family against čl. 13 st. 3 itself: the child's birth is entered in Kakanj, so the citizenship cannot be entered in
that register by an application the service in Zenica receives. -/
theorem conflict : GenuineConflict rulebookNorm registersNorm := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [rulebookNorm, Duty.toNorm, rulebook, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [registersNorm, Duty.toNorm, registersLaw, witness])
  · intro c ⟨hr, hl⟩
    have h : (1 : Nat) = 2 := (hr.2.trans hr.1).symm.trans hl
    cases h

/-- Control: where the register is kept at the place of birth (the parents live there, or have neither residence nor stay
registered), nothing collides with either law. -/
theorem no_collision_same_place (s : Situation) (h : registerOffice s = s.birthplace) :
    ¬ Collide rulebookNorm citizenshipNorm s ∧ ¬ Collide rulebookNorm registersNorm s :=
  ⟨fun hc => hc.2.2 ⟨s.birthplace, s.birthplace⟩ ⟨⟨rfl, rfl⟩, h.symm⟩,
   fun hc => hc.2.2 ⟨s.birthplace, s.birthplace⟩ ⟨⟨rfl, rfl⟩, h.symm⟩⟩

end BihLaw.Findings.Bih1939CrossCheck
