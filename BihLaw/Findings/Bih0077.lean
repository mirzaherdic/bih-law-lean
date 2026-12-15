import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0077: self-cleaning: a tenderer whose measures are judged adequate 'will not be excluded' (ZJN čl. 45 st. 5 tač. d, st. 7–8, 59/22) vs the tender of one who misrepresented qualification information is rejected (ZJN čl. 68 st. 1)

Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24; the corpus's consolidation, no
official consolidated text). Čl. 45 st. 5–9 as worded by 59/22; čl. 68 st. 1 as in 39/14. Formalized in
MH-313.

Čl. 45 st. 5 lets the contracting authority exclude 'iz učešća u postupku nabavke', for 12 months, a
candidate or tenderer in any of five situations, among them (tač. d) 'ako je kandidat/ponuđač lažno
prikazao činjenice pri dostavljanju podataka potrebnih za provjeru kvalifikacionih i/ili kriterija za
dodjelu ugovora'. Under st. 7 one 'kod kojeg su ostvarene osnove za isključenje iz člana 45. stav (5)' may
prove the measures it took (damages paid, cooperation with the investigating bodies, technical,
organisational and staff measures) to show its reliability 'bez obzira na postojanje relevantne osnove za
isključenje'; st. 8: 'Ugovorni organ neće isključiti kandidata/ponuđača iz postupka javne nabavke ako je
ocijenjeno da su preduzete mjere primjerene.' St. 9 denies st. 7 to one banned by a final judgment. Čl. 68
st. 1: 'Ugovorni organ odbacuje zahtjev za učešće ili ponudu ako kandidat/ponuđač … je lažno predstavio
informacije koje su dokaz ispunjavanja uslova iz čl. 45. do 51. ovog zakona'.

Modelling choices.
* Situation: one tender (or request to participate) in a procedure, by a tenderer that may have
  misrepresented, in it, information proving the qualification conditions of čl. 45–51 (this is both
  čl. 68 st. 1's ground and st. 5 tač. d's 'kvalifikacionih' ground), misrepresented award-criteria data
  (st. 5 tač. d only), be in another st. 5 situation (tač. a, b, c, e), have failed to submit the required
  evidence (čl. 68 st. 1), have submitted proof of st. 7 measures, and be under a ban of st. 9.
* Conduct: whether the tenderer stays in the procedure, its tender evaluated. Čl. 45 st. 8 forbids
  excluding it 'iz postupka javne nabavke'; čl. 68 st. 1 requires its tender to be rejected, which puts it
  out of the procedure. The law ties exclusion under čl. 45 to the tender's fate: a tender is acceptable
  only if the tenderer 'nije bio isključen u skladu s članom 45.' (čl. 2, 'Ponuda može biti: 1)
  prihvatljiva'). Reading 'isključiti' in st. 8 only as the 12-month bar of st. 5–6, separate from the
  rejection of the present tender, would let both be honoured (reject, and impose no bar): the finding's
  first doubt, `no_collision_if_bar_only`.
* 'ocijenjeno da su preduzete mjere primjerene' is the authority's assessment (st. 8 names what it weighs,
  'težinu i posebne okolnosti djela ili propusta', not when measures suffice): an `OpenTerm`. The
  conflict holds where the authority has found the measures adequate.
* St. 9 (a ban by final judgment, until it expires) is an `Exception` of st. 8.
* Neither norm is narrower: čl. 68 st. 1 also covers missing evidence without any measures; st. 8 also
  covers, say, collusion (st. 5 tač. a) with adequate measures. No clause orders them: st. 7's 'bez obzira
  na postojanje relevantne osnove za isključenje' sets aside the st. 5 ground, not čl. 68.
-/

namespace BihLaw.Findings.Bih0077

/-- A tender (or request to participate) and what the authority knows of its tenderer. -/
structure Tender where
  /-- In this tender the tenderer misrepresented information that proves the conditions of čl. 45–51
  (čl. 68 st. 1; st. 5 tač. d, 'kvalifikacionih'). -/
  misrepresentedQualification : Bool
  /-- It misrepresented data needed to check the award criteria (st. 5 tač. d only). -/
  misrepresentedAward : Bool
  /-- Another situation of st. 5 (tač. a, b, c or e). -/
  otherGround : Bool
  /-- It did not submit the required evidence, or submitted incomplete evidence (čl. 68 st. 1). -/
  missingEvidence : Bool
  /-- It submitted proof of measures under st. 7. -/
  measuresProved : Bool
  /-- It is banned from procurement by a final judgment, and the ban has not expired (st. 9). -/
  bannedByJudgment : Bool
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

/-- ZJN čl. 45 st. 8: "Mjere koje je preduzeo kandidat/ponuđač ocjenjuju se uzimajući u obzir težinu i
posebne okolnosti djela ili propusta, te je obavezan obrazložiti razloge prihvatanja ili neprihvatanja
mjera. Ugovorni organ neće isključiti kandidata/ponuđača iz postupka javne nabavke ako je ocijenjeno da su
preduzete mjere primjerene." -/
def adequate : OpenTerm Tender :=
  { term := "ocijenjeno da su preduzete mjere primjerene"
    source := lawSource "čl. 45 st. 8"
    decidedBy := "the contracting authority, reviewed by the URŽ on appeal"
    why := "the law names the kinds of measures (st. 7) and what is weighed (st. 8), not when they suffice" }

/-- ZJN čl. 45 st. 9: "Kandidat/ponuđač kojem je pravosnažnom presudom određena zabrana učešća u
postupcima javne nabavke na određeno vrijeme nema pravo korištenja mogućnosti iz stava (7) ovog člana do
isteka roka zabrane u državi u kojoj je presuda na snazi." -/
def judicialBan : Exception Tender :=
  { source := lawSource "čl. 45 st. 9", holds := fun t => t.bannedByJudgment = true }

/-- ZJN čl. 45 st. 7: "Kandidat/ponuđač kod kojeg su ostvarene osnove za isključenje iz člana 45. stav
(5) ovog zakona može ugovornom organu dostaviti dokaze o mjerama koje je preduzeo kako bi dokazao svoju
pouzdanost bez obzira na postojanje relevantne osnove za isključenje. …" St. 8 (above, `adequate`). St. 5
tač. d: "ako je kandidat/ponuđač lažno prikazao činjenice pri dostavljanju podataka potrebnih za provjeru
kvalifikacionih i/ili kriterija za dodjelu ugovora, ako je prikrio takve informacije ili nije u stanju
priložiti popratne dokumente;"

Conditions encoded: a ground of st. 5 (tač. d for qualification or award data, or another point); proof of
st. 7 measures; the authority's finding that they are adequate (open term); st. 9 as an exception.
Compliant: the tenderer stays in the procedure. -/
def selfCleaning : Norm Tender Bool :=
  { source := lawSource "čl. 45 st. 5 tač. d, st. 7–8"
    scope := fun t =>
      (t.misrepresentedQualification = true ∨ t.misrepresentedAward = true ∨ t.otherGround = true) ∧
        t.measuresProved = true ∧ adequate.Holds t
    exceptions := [judicialBan]
    deontic := .duty fun _ stays => stays = true }

/-- ZJN čl. 68 st. 1: "Ugovorni organ odbacuje zahtjev za učešće ili ponudu ako kandidat/ponuđač nije
dostavio tražene dokaze ili je dostavio nepotpune dokaze ili je lažno predstavio informacije koje su dokaz
ispunjavanja uslova iz čl. 45. do 51. ovog zakona;"

Conditions encoded: missing or incomplete evidence, or misrepresented information proving the conditions
of čl. 45–51. Compliant: the tender is rejected, so the tenderer does not stay in the procedure. -/
def rejection : Norm Tender Bool :=
  { source := lawSource "čl. 68 st. 1"
    scope := fun t => t.missingEvidence = true ∨ t.misrepresentedQualification = true
    deontic := .duty fun _ stays => stays = false }

/-- Witness: a tenderer that overstated a reference in this tender (qualification evidence under čl. 49),
submitted every document asked for, then proved self-cleaning measures, and is under no judicial ban. -/
def witness : Tender :=
  { misrepresentedQualification := true, misrepresentedAward := false, otherGround := false,
    missingEvidence := false, measuresProved := true, bannedByJudgment := false }

/-- A tenderer that colluded with another (st. 5 tač. a), misrepresented nothing, submitted every
document, and proved self-cleaning measures: under st. 8 only, once found adequate. -/
def collusion : Tender :=
  { witness with misrepresentedQualification := false, otherGround := true }

/-- A tenderer that left out a required document and took no measures: under čl. 68 st. 1 only. -/
def missing : Tender :=
  { witness with misrepresentedQualification := false, missingEvidence := true, measuresProved := false }

theorem selfCleaning_applies {t : Tender} (hs : selfCleaning.scope t) (hb : t.bannedByJudgment = false) :
    selfCleaning.applies t := by
  refine ⟨hs, ?_⟩
  intro e he
  simp only [selfCleaning, List.mem_singleton] at he
  subst he
  simp [judicialBan, hb]

/-- In the witness, once the authority finds the measures adequate, st. 8 forbids excluding the tenderer
and čl. 68 st. 1 requires its tender to be rejected. -/
theorem collide (h : Determined [adequate] witness) : Collide selfCleaning rejection witness :=
  ⟨selfCleaning_applies ⟨Or.inl rfl, rfl, h adequate (List.Mem.head _)⟩ rfl,
    Norm.applies_of_no_exceptions rfl (Or.inr rfl),
    fun c ⟨h1, h2⟩ => by rw [h1] at h2; cases h2⟩

theorem incomparable (h : Determined [adequate] collusion) :
    ¬ MoreSpecific selfCleaning rejection ∧ ¬ MoreSpecific rejection selfCleaning :=
  ⟨not_moreSpecific_of (t := collusion) ⟨Or.inr (Or.inr rfl), rfl, h adequate (List.Mem.head _)⟩
      (show ¬ (false = true ∨ false = true) by decide),
    not_moreSpecific_of (t := missing) (Or.inl rfl) (fun ⟨_, h, _⟩ => Bool.noConfusion h)⟩

/-- The witness in words: a tenderer states in its tender a reference it did not perform (qualification
evidence under čl. 49), which is found out. It then proves that it paid the damage, cooperates with the
investigating bodies and dismissed the staff responsible (st. 7), and the contracting authority finds
these measures adequate. Čl. 45 st. 8 forbids excluding it from the procurement procedure; čl. 68 st. 1
requires its tender to be rejected for the misrepresented qualification information. No conduct meets
both. One act, conditions that cross (shown with a colluding tenderer whose measures are found adequate,
under st. 8 only, and a tenderer with a missing document, under čl. 68 st. 1 only), no clause on
priority: the collision is genuine, if the authority so determines the open term. -/
theorem conflict (h : Determined [adequate] witness) (h' : Determined [adequate] collusion) :
    GenuineConflict selfCleaning rejection :=
  ⟨witness, collide h,
    unsettled_within_act_of_incomparable rfl (incomparable h').1 (incomparable h').2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other reading of 'isključiti': only the 12-month bar of st. 5–6, a decision apart from the fate of
the present tender. Conduct is then a pair (tender kept, bar imposed): st. 8 forbids the bar, čl. 68 st. 1
requires the rejection, and rejecting the tender with no bar meets both. -/
def selfCleaningBar : Norm Tender (Bool × Bool) :=
  { source := selfCleaning.source, scope := selfCleaning.scope, exceptions := selfCleaning.exceptions
    deontic := .duty fun _ c => c.2 = false }

def rejectionPair : Norm Tender (Bool × Bool) :=
  { source := rejection.source, scope := rejection.scope
    deontic := .duty fun _ c => c.1 = false }

theorem no_collision_if_bar_only (t : Tender) : ¬ Collide selfCleaningBar rejectionPair t :=
  fun ⟨_, _, h⟩ => h (false, false) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0077
