cd "C:\Users\harip\Downloads\Urban_Planning_Gentrification" 

** publicfinance 
* hcdshare is percent of total expenditure that goes to housing and community development 
 
clear 
import dbase using "publicfinance/City92.dbf"
gen cofips=FIPST+FIPCNT 
gen y97=0
collapse (sum) HCDEV TOTEXP, by(y97 cofips)
save publicfinance, replace 
	
clear 
import dbase using "publicfinance/City97.dbf"
gen cofips=FIPST+FIPCNT 
gen y97=1 
collapse (sum) HCDEV TOTEXP, by(y97 cofips)
append using publicfinance
gen hcdshare=100*HCDEV/TOTEXP 
keep cofips y97 hcdshare 
save publicfinance, replace 

sum hcdshare if y97==1
sum hcdshare if y97==0
* means for both years are slightly less than 4. Dummy variable for hcdshare>=4 shows counties with above-average housing budgets 
gen hihcdshare=0 
replace hihcdshare=1 if hcdshare>=4
destring cofips, replace 
save publicfinance, replace 

** msa crosswalk 

import excel "qcew-county-msa-csa-crosswalk.xlsx", sheet("Dec. 2003 Crosswalk") firstrow clear
gen msa=substr(MSACode,2,4)
rename CountyCode cofips 
keep cofips msa 
destring, replace 
save crosswalk, replace 

** publicfinance by msa 

clear 
import dbase using "publicfinance/City92.dbf"
rename FIPMSA msa 
gen y97=0
collapse (sum) HCDEV TOTEXP, by(y97 msa)
save publicfinancemsa, replace 
	
clear 
import dbase using "publicfinance/City97.dbf"
rename FIPMSA msa 
gen y97=1 
collapse (sum) HCDEV TOTEXP, by(y97 msa)
append using publicfinancemsa 
gen hcdshare=100*HCDEV/TOTEXP 
keep msa y97 hcdshare 
save publicfinancemsa, replace 

sum hcdshare if y97==1
sum hcdshare if y97==0
* means for both years are slightly less than 4. Dummy variable for hcdshare>=4 shows counties with above-average housing budgets 
gen hihcdshare=0 
replace hihcdshare=1 if hcdshare>=4
drop if msa==""
destring msa, replace 
save publicfinancemsa, replace 

** fmr 

clear 
import dbase using "fmrhist/FMRHIST.dbf" 
gen var=strlen(ID_AGIS2)
gen cofips=substr(ID_AGIS2,5,5) 
drop if var==7 
* estimating the 45th percentile for 1997 by adding the difference between the proposed 45th and proposed 40th percentiles in 1995 to the proposed 40th percentile for 1997. using the proposed 45th percentile for 1992 
gen fmr97=FMR97P40+FMR95P45-FMR95P40 
rename FMR292F fmr92 
keep cofips fmr92 fmr97
tostring fmr*, replace 
destring, replace 
drop if cofips>57000
reshape long fmr, i(cofips) j(year 92 97)
save fmr, replace 

clear 
import excel "SeriesReport-20251002151950_dedb26.xlsx", sheet("BLS Data Series") cellrange(A12:B27) firstrow
rename (Year Annual) (year CPI) 
replace year=year-1900 
drop if year!=92 & year!=97
save cpi, replace 
merge 1:m year using fmr 
gen y97=0 
replace y97=1 if year==97 
drop _merge year 
replace fmr=100*fmr/CPI 
gen lfmr=log(fmr)
*now fmr is adjusted for inflation and is in 1982-1984 dollars 
drop CPI 
save fmr, replace 

** fmr by msa 

clear 
import dbase using "fmrhist/FMRHIST.dbf" 
gen var=strlen(ID_AGIS2)
keep if var == 7 
gen msa=substr(ID_AGIS2,4,4)  
save fmrmsa, replace 
* estimating the 45th percentile for 1997 by adding the difference between the proposed 45th and proposed 40th percentiles in 1995 to the proposed 40th percentile for 1997. using the proposed 45th percentile for 1992 
gen fmr97=FMR97P40+FMR95P45-FMR95P40 
rename FMR292F fmr92 
keep msa fmr92 fmr97 
tostring fmr*, replace 
destring, replace 
reshape long fmr, i(msa) j(year 92 97)
tostring msa, replace 
save fmrmsa, replace 

clear 
import excel "SeriesReport-20251002151950_dedb26.xlsx", sheet("BLS Data Series") cellrange(A12:B27) firstrow
rename (Year Annual) (year CPI) 
replace year=year-1900 
drop if year!=92 & year!=97
merge 1:m year using fmrmsa 
gen y97=0 
replace y97=1 if year==97 
drop _merge year 
replace fmr=100*fmr/CPI 
gen lfmr=log(fmr)
*now fmr is adjusted for inflation and is in 1982-1984 dollars 
drop CPI 
destring msa, replace 
drop if fmr==.
save fmrmsa, replace 

** lihtc 

clear 
import delimited "subsidized_housing_levels/lihtcpub/LIHTCPUB.csv"
gen cofips=substr(fips1990,1,5)
gen var=substr(cofips,3,1)
destring var, replace ignore("X") 
drop if var==.
keep cofips n_units li_units yr_pis metro 
rename yr_pis year 
replace year=year-1900 
drop if year!=92 & year!=97
collapse (sum) n_units li_units, by(cofips year) 
gen y97=0
replace y97=1 if year==97 
drop year 
destring cofips, replace 
save lihtc, replace 

** agerace 

clear 
import delimited "agerace/stch-icen1992.txt" 
gen year=substr(v1,1,2)
gen cofips=substr(v1,5,5)
gen age=substr(v1, 11,2) 
gen racesex=substr(v1,14,1)
gen hisp=substr(v1,16,1)
gen pop=substr(v1,17,7)
drop v1 
destring, replace 
tostring cofips, replace 
gen race="black"
replace race="white" if racesex<3
replace race="other" if racesex>4
collapse (sum) pop, by(year cofips age race hisp)
save agerace, replace 

clear 
import delimited "agerace/stch-icen1997.txt" 
gen year=substr(v1,1,2)
gen cofips=substr(v1,5,5)
gen age=substr(v1, 11,2) 
gen racesex=substr(v1,14,1)
gen hisp=substr(v1,16,1)
gen pop=substr(v1,17,7)
drop v1 
destring, replace 
tostring cofips, replace 
gen race="black"
replace race="white" if racesex<3
replace race="other" if racesex>4
collapse (sum) pop, by(year cofips age race hisp)
append using agerace 
gen var=strlen(cofips)
replace cofips="0"+cofips if var==4
drop var 
save agerace, replace 

collapse (sum) totpop=pop, by(year cofips)
merge 1:m cofips year using agerace 
drop _merge 
save agerace, replace 

gen agegroup="working age" 
replace agegroup="not working age" if age<6 
replace agegroup="retirement age" if age>12 
drop age 
save agerace, replace 

keep if race=="black" 
collapse (sum) blackpop=pop, by(year cofips)
merge 1:m year cofips using agerace 
drop _merge 
save agerace, replace 
keep if race=="white" 
collapse (sum) whitepop=pop, by(year cofips)
merge 1:m year cofips using agerace 
drop _merge 
save agerace, replace 
keep if hisp==2
collapse (sum) hisppop=pop, by(year cofips) 
merge 1:m year cofips using agerace
drop _merge 
save agerace, replace 
keep if agegroup=="not working age" 
collapse (sum) notworkingagepop=pop, by(year cofips) 
merge 1:m year cofips using agerace
drop _merge 
save agerace, replace 
keep if agegroup=="working age" 
collapse (sum) workingagepop=pop, by(year cofips) 
merge 1:m year cofips using agerace
drop _merge 
save agerace, replace 
keep if agegroup=="retirement age" 
collapse (sum) retirementagepop=pop, by(year cofips) 
merge 1:m year cofips using agerace
drop _merge 
save agerace, replace 

gen percblack=100*blackpop/totpop 
gen percwhite=100*whitepop/totpop 
gen perchisp=100*hisppop/totpop 
gen percnotworkingage=100*notworkingagepop/totpop 
gen percworkingage=100*workingagepop/totpop 
gen percretirementage=100*retirementagepop/totpop 
keep year cofips totpop perc* 
save agerace, replace 

sort year cofips totpop perc* 
quietly by year cofips totpop perc*:  gen dup = cond(_N==1,0,_n)
drop if dup>1
drop dup 
gen y97=0 
replace y97=1 if year==97 
drop year 
destring cofips, replace 
save agerace, replace 

** agerace by msa 

clear 
import delimited "agerace/stch-icen1992.txt" 
gen year=substr(v1,1,2)
gen cofips=substr(v1,5,5)
gen age=substr(v1, 11,2) 
gen racesex=substr(v1,14,1)
gen hisp=substr(v1,16,1)
gen pop=substr(v1,17,7)
drop v1 
destring, replace 
tostring cofips, replace 
gen race="black"
replace race="white" if racesex<3
replace race="other" if racesex>4
collapse (sum) pop, by(year cofips age race hisp)
save ageracemsa, replace 

clear 
import delimited "agerace/stch-icen1997.txt" 
gen year=substr(v1,1,2)
gen cofips=substr(v1,5,5)
gen age=substr(v1, 11,2) 
gen racesex=substr(v1,14,1)
gen hisp=substr(v1,16,1)
gen pop=substr(v1,17,7)
drop v1 
destring, replace 
tostring cofips, replace 
gen race="black"
replace race="white" if racesex<3
replace race="other" if racesex>4
collapse (sum) pop, by(year cofips age race hisp)
append using ageracemsa 
destring cofips, replace 
save ageracemsa, replace 

merge m:1 cofips using crosswalk 
keep if _merge==3
drop _merge cofips 
save ageracemsa, replace 

collapse (sum) totpop=pop, by(year msa)
merge 1:m msa year using ageracemsa 
drop _merge 
save ageracemsa, replace 

gen agegroup="working age" 
replace agegroup="not working age" if age<6 
replace agegroup="retirement age" if age>12 
drop age 
save ageracemsa, replace 

keep if race=="black" 
collapse (sum) blackpop=pop, by(year msa)
merge 1:m year msa using ageracemsa 
drop _merge 
save ageracemsa, replace 
keep if race=="white" 
collapse (sum) whitepop=pop, by(year msa)
merge 1:m year msa using ageracemsa 
drop _merge 
save ageracemsa, replace 
keep if hisp==2
collapse (sum) hisppop=pop, by(year msa) 
merge 1:m year msa using ageracemsa
drop _merge 
save ageracemsa, replace 
keep if agegroup=="not working age" 
collapse (sum) notworkingagepop=pop, by(year msa) 
merge 1:m year msa using ageracemsa
drop _merge 
save ageracemsa, replace 
keep if agegroup=="working age" 
collapse (sum) workingagepop=pop, by(year msa) 
merge 1:m year msa using ageracemsa
drop _merge 
save ageracemsa, replace 
keep if agegroup=="retirement age" 
collapse (sum) retirementagepop=pop, by(year msa) 
merge 1:m year msa using ageracemsa
drop _merge 
save ageracemsa, replace 

gen percblack=100*blackpop/totpop 
gen percwhite=100*whitepop/totpop 
gen perchisp=100*hisppop/totpop 
gen percnotworkingage=100*notworkingagepop/totpop 
gen percworkingage=100*workingagepop/totpop 
gen percretirementage=100*retirementagepop/totpop 
keep year msa totpop perc* 
save ageracemsa, replace 

sort year msa totpop perc* 
quietly by year msa totpop perc*:  gen dup = cond(_N==1,0,_n)
drop if dup>1
drop dup 
gen y97=0 
replace y97=1 if year==97 
drop year 
save ageracemsa, replace 

** income 

import excel "Table.xlsx", sheet("Table") cellrange(A6:F9446) firstrow clear
rename (GeoFips E F) (cofips income92 income97) 
keep if LineCode=="3" 
keep cofips income* 
reshape long income, i(cofips) j(year) 
gen y97=0 
replace y97=1 if year==97 
drop year 
save income, replace 

use cpi, clear 
gen y97=0 
replace y97=1 if year==97 
merge 1:m y97 using income 
drop _merge year 
destring income, replace force 
replace income=100*income/CPI 
*now income is adjusted for inflation and is in 1982-1984 dollars 
destring cofips, replace
drop CPI 
drop if income==. 
save income, replace 

** income by msa 

import excel "Table.xlsx", sheet("Table") cellrange(A6:F9446) firstrow clear
rename (GeoFips E F) (cofips pop92 pop97) 
keep if LineCode=="2" 
keep cofips pop* 
reshape long pop, i(cofips) j(year)
destring, replace force 
save countypop, replace 

import excel "Table.xlsx", sheet("Table") cellrange(A6:F9446) firstrow clear
rename (GeoFips E F) (cofips income92 income97) 
keep if LineCode=="1" 
keep cofips income* 
destring cofips income*, replace force 
reshape long income, i(cofips) j(year)
merge 1:1 cofips year using countypop 
drop _merge 
drop if income==.

save incomemsa, replace 

use cpi, clear 
gen y97=0 
replace y97=1 if year==97 
merge 1:m year using incomemsa  
drop _merge 
replace income=100*income/CPI 
*now income is adjusted for inflation and is in 1982-1984 dollars 
save incomemsa, replace 

use incomemsa, clear 
merge m:1 cofips using crosswalk 
keep if _merge==3
drop cofips _merge CPI 
save incomemsa, replace 
*collapse (sum) pop income by(msa year) 
*error: factor-variable operators not allowed 
*gen y97=0 
*replace y97=1 if year==97 
*drop year 
*save incomemsa, replace 

** merge 

use publicfinance, clear 
merge 1:1 cofips y97 using agerace 
*856 matches. publicfinance has 858 observations 
keep if _merge==3 
drop _merge 
merge 1:1 cofips y97 using income 
*844 matches 
keep if _merge==3 
drop _merge 
save urbandata, replace 

use urbandata, clear 
destring cofips, replace 
save urbandata, replace 
use fmr, clear 
destring cofips, replace 
merge 1:1 cofips y97 using urbandata 
* only 30 matches using county codes, trying msa codes instead 
use publicfinancemsa, clear 
merge 1:1 msa y97 using fmrmsa 
*610 matches 
keep if _merge==3 
drop _merge 
sort msa 
quietly by msa:  gen dup = cond(_N==1,0,_n)
drop if dup==0 
drop dup 
save urbandatamsa, replace 
merge 1:1 msa y97 using ageracemsa 
*only 45 merges now, and the error earlier with income 
*omit controls for fmr 

use urbandata, clear 
merge 1:1 cofips y97 using lihtc 
* 444 matches 
keep if _merge==3 
drop _merge 
sort cofips 
quietly by cofips:  gen dup = cond(_N==1,0,_n)
drop if dup==0 
drop dup 
save lihtcurbandata, replace 

** regressions 

* controls: age, income, population 
* predictors: race, fmr, lihtc 

use urbandata, clear 
sum hcdshare percblack percwhite 
count if hihcdshare==1
gen hihcdsharey97=hihcdshare*y97 
xtset cofips y97 
xtreg percblack hihcdshare y97 hihcdsharey97, fe r 
xtreg percwhite hihcdshare y97 hihcdsharey97, fe r 

use urbandatamsa, clear 
gen hihcdsharey97=hihcdshare*y97 
xtset msa y97 
xtreg lfmr hihcdshare y97 hihcdsharey97, fe r 
* robustness check 
xtreg fmr hihcdshare y97 hihcdsharey97, fe r 

use lihtcurbandata, clear 
sum li_units n_units 
count if hihcdshare==1
gen hihcdsharey97=hihcdshare*y97 
xtset cofips y97 
xtreg li_units hihcdshare y97 hihcdsharey97, fe r 
* robustness check 
xtreg n_units hihcdshare y97 hihcdsharey97, fe r 
