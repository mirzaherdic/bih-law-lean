import BihLaw.Findings.Bih4154

/-!
# BIH-4156: a public event reported late must be banned (KS Zakon o javnom okupljanju čl. 29 st. 1 tač. a) vs freedom of expression, limited only where necessary (European Convention čl. 10, Covenant čl. 19)

Formalized in MH-3664. Treaty norms, open terms, the witness, the general proof, the controls and the judgments read: `BihLaw/Findings/Bih4154.lean`.

**The cantonal law** (Službene novine Kantona Sarajevo 32/09, 11/11):
* čl. 29 st. 1: 'Nadležni policijski organ će rješenjem zabraniti održavanje javne priredbe ako: a) nije blagovremeno i uredno prijavljena'. Danger (d), the place (c) and measures not carried out (b) are grounds of their own. St. 2: the ruling must be
  made 'najkasnije 48 sati prije početka održavanja javne priredbe'.
* čl. 27 st. 2: 'Javna priredba se prijavljuje najkasnije sedam dana prije početka njenog održavanja.' The shorter time for special reasons (čl. 10 st. 4) is a rule on peaceful assemblies, and čl. 31 applies only čl. 17 to 24 to events.
* čl. 25 st. 1: events are gatherings 'radi ostvarivanja prihoda u okviru registrovane djelatnosti koja, s obzirom na očekivani broj učesnika i prirodu priredbe zahtijevaju preduzimanje posebnih mjera sigurnosti'.
* čl. 23 tač. e, applied by čl. 31, empowers officers ('ovlašćeni su') to stop an event not reported in time. A power; the ban of čl. 29 is none.
* čl. 5 st. 1: 'Samo ovim Zakonom mogu se propisati ograničenja slobode javnog okupljanja koja su nužna u demokratskom društvu …' says which act may lay limits down and gives the police no test in the single case: an inference, as in BIH-3378
  (`Bih4154.no_collision_if_art5_is_a_condition` for the other reading).
-/

namespace BihLaw.Findings.Bih4156

open BihLaw BihLaw.Findings.Bih4154

def ksSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Kantona Sarajevo 32/09, 11/11", article := "čl. 29 st. 1 tač. a, čl. 27 st. 2" }

/-- Čl. 29 st. 1 tač. a and st. 2 (48 hours), čl. 27 st. 2 (seven days), čl. 25 st. 1 (the definition, with its need for security). -/
def ban : Norm Event Banned := lateReportBan ksSource true 48

/-- The witness in words: a theatre company whose registered business is performing reports an evening of political satire with sold tickets, in full, six days before it instead of seven. The police have four days to rule. Nothing suggests a danger. Čl. 29
st. 1 tač. a has them forbid it. If that is not necessary in a democratic society in this case, čl. 10 of the Convention forbids them to. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict ban freedom :=
  conflict_of "Sarajevo" _ rfl true (by decide) h

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds witness) : GenuineConflict ban freedomCovenant :=
  conflict_covenant_of "Sarajevo" _ rfl true (by decide) h

end BihLaw.Findings.Bih4156
