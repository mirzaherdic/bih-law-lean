import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0091: confidential supervisory information may be disclosed only in a form that does not identify the bank (Zakon o Agenciji FBiH čl. 39 st. 1–2) vs the Agency must give the shareholders a report on the bank's operation based on its supervision (ZoB čl. 165 st. 2)

Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine (Službene novine Federacije BiH 75/17, not
amended) and Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26; the corpus's rebuild,
no official consolidated text; čl. 164 and 165 are as enacted in 27/17). Formalized in MH-122.

Where a bank does not carry out the Agency's order to convene its general meeting (ZoB čl. 164 st. 1
tač. c), the Agency may convene it itself (čl. 165 st. 1), and then 'Agencija će za potrebe skupštine,
na osnovu obavljenog nadzora, sačiniti izvještaj o poslovanju banke i učiniti ga dostupnim dioničarima'
(st. 2). The Zakon o Agenciji makes everything the Agency's authorised persons learned in their work
'povjerljive informacije' (čl. 39 st. 1) and forbids disclosing them 'bilo kojem drugom licu … osim u
zajedničkom ili sažetom obliku, na osnovu kojeg nije moguće utvrditi pojedine banke' (st. 2). A report
on the operation of one bank, made for that bank's shareholders, identifies the bank.

Modelling choices.
* Situation: the information on one bank's operation the Agency has, as far as a report on that bank to
  its shareholders would carry it. Whether it was learned in supervision; whether the bank failed to
  carry out a čl. 164 st. 1 tač. c order and the Agency convened the meeting (čl. 165 st. 1); the two
  cases čl. 39 st. 3 takes out of the ban (criminal proceedings; bankruptcy or liquidation).
* Conduct: whether the Agency makes the report on the bank available to its shareholders. Because the
  report is on one named bank, making it available is disclosure in a form that identifies the bank;
  this is fixed by the situation type, for both norms alike.
* Čl. 39 st. 3 is written as two `Exception`s of the ban. The other provisions that let the Agency
  disclose do not reach shareholders: čl. 40 lists the Agency's own uses, čl. 41 st. 1 the recipients
  to whom it may disclose (supervisors, courts, auditors, deposit insurance, …; not shareholders), čl. 42
  agreements with those recipients. ZoB has no clause on the Agency's confidentiality.
* Priority: one legal order and rank, two acts. ZoB čl. 165 st. 2 is narrower (its scope implies the
  ban's: a report 'na osnovu obavljenog nadzora' carries information learned in supervision) and older
  (ZoB 27/17 in force 20. 4. 2017, čl. 254); the Zakon o Agenciji is the later act (75/17 published
  4. 10. 2017, in force on the eighth day, čl. 54: 12. 10. 2017). *Lex posterior generalis* against
  *lex prior specialis*: the rules point opposite ways (`unsettled_specialis_posterior`). Neither act
  says it applies notwithstanding the other or yields to it.
-/

namespace BihLaw.Findings.Bih0091

/-- The information a report on one bank's operation to its shareholders would carry. -/
structure Situation where
  /-- Learned by the Agency's authorised persons in supervision or their duties (ZoA čl. 39 st. 1). -/
  fromSupervision : Bool
  /-- The bank did not carry out the order to convene its meeting (ZoB čl. 164 st. 1 tač. c) and the
  Agency convened it (čl. 165 st. 1). -/
  agencyConvened : Bool
  /-- The information is necessary for criminal proceedings (ZoA čl. 39 st. 3 tač. a). -/
  criminalProceedings : Bool
  /-- The bank is in bankruptcy or liquidation and the information is needed for the creditors'
  claims (ZoA čl. 39 st. 3 tač. b). -/
  insolvency : Bool
  deriving Repr

/-- Conduct: the Agency makes the report on the bank available to its shareholders. -/
abbrev Disclose := Bool

def zoaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 75/17", article }

def zobSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

/-- ZoA čl. 39 st. 3 tač. a: "ako je povjerljiva informacija neophodna za provođenje krivičnog
postupka". -/
def criminalException : Exception Situation :=
  { source := zoaSource "čl. 39 st. 3 tač. a", holds := fun s => s.criminalProceedings = true }

/-- ZoA čl. 39 st. 3 tač. b: "u slučaju stečaja ili likvidacije povjerljive informacije koje su
neophodne za rješavanje potraživanja povjerioca …". -/
def insolvencyException : Exception Situation :=
  { source := zoaSource "čl. 39 st. 3 tač. b", holds := fun s => s.insolvency = true }

/-- ZoA čl. 39 st. 1: "Povjerljive informacije su podaci, činjenice i okolnosti koje su ovlaštena lica
Agencije saznala na osnovu obavljanja poslova iz svoje nadležnosti … Ovlaštena lica moraju čuvati sve
informacije koje su dobili tokom supervizije ili obavljanja svojih dužnosti za Agenciju kao
povjerljive." St. 2: "Povjerljive informacije ne smiju se otkrivati bilo kojem drugom licu ili državnom
tijelu osim u zajedničkom ili sažetom obliku, na osnovu kojeg nije moguće utvrditi pojedine banke …"

Conditions encoded: the information was learned in supervision; the form identifies the bank (the
situation type: a report on one bank). St. 3 as exceptions. Compliant: not disclosed. -/
def confidentiality : Norm Situation Disclose :=
  { source := zoaSource "čl. 39 st. 1–2"
    enacted := 20171012
    scope := fun s => s.fromSupervision = true
    exceptions := [criminalException, insolvencyException]
    deontic := .duty fun _ disclose => disclose = false }

/-- ZoB čl. 165 st. 1: "Ako banka nije izvršila naloženu mjeru Agencije iz člana 164. stav (1) tačka
c) ovog zakona na način i u rokovima utvrđenim od Agencije, skupštinu banke može sazvati Agencija …"
St. 2: "Agencija će za potrebe skupštine, na osnovu obavljenog nadzora, sačiniti izvještaj o poslovanju
banke i učiniti ga dostupnim dioničarima."

Conditions encoded: the Agency convened the meeting under st. 1; the report rests on its supervision
('na osnovu obavljenog nadzora'). Compliant: the report is made available to the shareholders. -/
def shareholdersReport : Norm Situation Disclose :=
  { source := zobSource "čl. 165 st. 2"
    enacted := 20170420
    scope := fun s => s.agencyConvened = true ∧ s.fromSupervision = true
    deontic := .duty fun _ disclose => disclose = true }

/-- Witness: a bank ignores the Agency's order to convene its meeting; the Agency convenes it and must
report on the bank's operation from its inspection; no criminal proceedings, no bankruptcy or
liquidation. -/
def witness : Situation :=
  { fromSupervision := true, agencyConvened := true, criminalProceedings := false, insolvency := false }

theorem collide : Collide confidentiality shareholdersReport witness := by
  refine ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  · intro e he
    simp only [confidentiality, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [criminalException, insolvencyException, witness]
  · intro disclose ⟨h1, h2⟩
    simp only at h1 h2
    rw [h1] at h2
    cases h2

/-- ZoB čl. 165 st. 2 is strictly narrower than the ban: its scope implies the ban's, and supervisory
information outside an Agency-convened meeting falls under the ban only. -/
theorem moreSpecific : MoreSpecific shareholdersReport confidentiality :=
  ⟨fun _ h => h.2,
    ⟨{ fromSupervision := true, agencyConvened := false, criminalProceedings := false,
        insolvency := false }, rfl, fun h => Bool.noConfusion h.1⟩⟩

/-- The witness in words: a bank does not convene the general meeting the Agency ordered (ZoB čl. 164
st. 1 tač. c); the Agency convenes it (čl. 165 st. 1) and must make a report on that bank's operation,
based on its supervision, available to the shareholders (st. 2). The report carries information the
Agency's staff learned in supervision, in a form that identifies the bank, to persons the Zakon o
Agenciji does not let it disclose to (čl. 39 st. 2; neither case of st. 3, nor a recipient of čl. 41).
The Agency cannot both make the report available and keep it back. ZoB is the special and earlier law,
the Zakon o Agenciji the general and later one: the priority rules point opposite ways, so the conflict
is genuine. -/
theorem conflict : GenuineConflict confidentiality shareholdersReport :=
  have h := unsettled_specialis_posterior (a := shareholdersReport) (b := confidentiality)
    ⟨rfl, rfl, moreSpecific⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩
  ⟨witness, collide, h.2, h.1⟩

end BihLaw.Findings.Bih0091
