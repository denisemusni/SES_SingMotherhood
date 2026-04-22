
/*******************************************************************************************************************
The Changing Links Between Socioeconomic Status and Single Women's Entry Into Parenthood (Musni and Schnor, 2025)
********************************************************************************************************************/

/*********************************************************
DATA PREP FILE 7
April 2026
Final datasets: 2000-2015 prep, 1995-2015 prep
*********************************************************/

cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Outputs/Final - July 2024/"


/* BOOKMARKS

	1 - 2000 - 2015
	2 - 1995 - 2015

*/


****************************************************
**# Bookmark #1 Setting up data from 2000 to 2015 
****************************************************

//Restrictions, sampling 

	//2000 to 2015, ages 25 to 49 
	
	//I start with all women who were 14 to 49 from 1995 to 2015 - I made this dataset before
	use "/home/dmusni/PAPER 1 - FamTies, SES singmom/DM_women14to49_larger.dta", clear //4,826,848 

	//I keep only women born between 1950 and 1990, because they would be 25 to 49 from 2000 to 2015
	gen yrborn = year(bthdate)
	drop if yrborn<1950  //this should then be 1950
	drop if yrborn>1990
	//3,678,744
	
	//I remove women with children born before 2000
	drop if firstbirth<2000 & firstbirth!=. // 2,106,875

	//I drop women who are dead before 2000
	drop if dthdate!=. & (year(dthdate) < 2000) // 2,100,703
	
	//I tag foreign-born women 
	gen foreignborn = bthcountry!="150" 
	tab foreignborn // 37%
	
	/*Why place of birth instead of citizenship? 
	
	Place of birth is an unchanging variable, and not influenced by naturalization. 
	Of course it is possible that due to circumstances, they were just born somewhere but their parents are Belgian, but this would not be very 	
	common. Reflects origins regardless of current citizenship.
	
	From Statbel: The country of birth is a better indicator of whether someone has migrated to Belgium or not.
	On 01/01/2023, 65.5% of the Belgian population was Belgian with a Belgian background, 21.0% was Belgian with a foreign 
	background and 13.4% was non-Belgian */

	
	//I get key information for parents - sex and country of birth 
	rename ID_DEMO_C idwom
	forvalues x = 1/2 {
		rename idpar`x' ID_DEMO_C 
		merge m:1 ID_DEMO_C using "/mnt/DEMO_FAMILYTIES/t_2021_092_basis_c.dta", keepusing(cd_sex cd_cntry_bth)
		drop if _merge==2
		drop _merge
		gen p`x'mom = cd_sex==2
		gen p`x'dad = cd_sex==1
		gen p`x'foreign = cd_cntry_bth!="150"
		rename ID_DEMO_C idpar`x' 
		drop cd_sex cd_cntry_bth	
	}
	rename idwom ID_DEMO_C
	
	save DM_chless2000to2015.dta, replace 
	
	
//SES: Education - I take education as a static varibale, using detailed ISCED code 

	merge m:1 ID_DEMO_C using "/mnt/DEMO_FAMILYTIES/t_2021_092_c2011_c.dta", keepusing(CD_ISCED_DET)
	drop if _merge==2
	drop _merge 
	
	encode CD_ISCED_DET, gen(womedisced)
	recode womedisced (1/7 = 1 "Low - No dip, prim, low scdry") /// Code 0 10 20 21 22 23 24
	                  (8/17 = 2 "Medium - Upper scdry, post-sec non tert") /// Code 30 31 32 33 34 40 41 42 43 44
			  (18/21 = 3 "High1 - Short non-uni tert") /// Code 50 51 52 53
			  (22/26 = 4 "High2 - Long non-uni, grad. non-uni, university+") /// Code 54 55 56 57 60
			  (27 = 99 "Unknown"), gen(womedu2)
	recode womedu2 (. = 99)
	
	
	/* Categories: try to see which ones have no educ
	0	Pas de diplôme
	10	Enseignement primaire
	20	Enseignement secondaire inférieur
	21	Enseignement secondaire inférieur général
	22	Enseignement secondaire inférieur technique
	23	Enseignement secondaire inférieur artistique
	24	Enseignement secondaire inférieur professionnel 
	30	Enseignement secondaire supérieur
	31	Enseignement secondaire général supérieur 
	32	Enseignement secondaire supérieur technique 
	33	Enseignement secondaire supérieur  artistique
	34	Enseignement secondaire supérieur professionnel 
	40	Post-secondaire non supérieur
	41	Post-secondaire non supérieur général
	42	Post-secondaire non supérieur technique
	43	Post-secondaire non supérieur artistique
	44	Post-secondaire non supérieur professionnel
	50	Enseignement supérieur
	51	Enseignement supérieur non-universitaire de type court (1cycle), graduat (A1), baccalauréat professionnalisant
	52	Bachelier académique haute école 
	53	Formations continuées post-graduat ou post-baccalauréat (Spécialisation, Banaba, …)
	54	Enseignement supérieur non-universitaire de type long (2cycles), master dans une haute école
	55	Bachelier académique à l'université
	56	Enseignement universitaire: licence, ingénieur, master, …
	57	Formations continuées post-licence/post-master… (spécialisation, Manama…)
	60	Doctorat avec thèse
	UNK	Inconnu
	NAP	Personnes de moins de 15 ans
	*/

//Creating other variables 
	
	//Cohort
	recode yrborn (min/1969 = 1  "<70s") (1970/1979 = 2 "70s") (1980/1989 = 3 "80s") (1990/max = 4 "90s+"), gen(cohort)
	recode cohort (1/2 = 1  "<80s") (3/4 = 2 "80s+"), gen(cohort2)
	recode yrborn (min/1959 = 1 "<60s") (1960/1969 = 2 "60s") (1970/1979 = 3 "70s") (1980/max = 4 "80s+"), gen(cohort3)
	recode cohort3 (1/2 = 1 "<70s") (3 = 2 "70s") (4 = 3 "80s+"), gen(cohort4)
	
	//Region of birth
	merge m:1 ID_DEMO_C using "/mnt/DEMO_FAMILYTIES/t_2021_092_basis_c.dta", keepusing(cd_refnis_bth)
	drop if _merge==2
	drop _merge 
	destring cd_refnis_bth, gen(refbth)
	recode refbth (11001/13053=1 "Flanders") (23002/24137=1) (31003/38025=1) (41002/46025=1) (71002/73109=1) ///
	              (25005/25124=2 "Wallonia") (51004/58004=2) (61003/64076=2) (81001/93090=2) (21001/21019=3 "Brussels"), gen(region)
	recode region (21204=3) (23001/25004=2) (31001/38028=1) (41001/46028=1) (51001/61002=2) (71001=1) //0.03% missing 
	recode region (.=99)
	tab region 
	compress
	recode region (99=98) if foreignborn==1 //foreignborn as separate 
	
	//birthdays (origin and exit) -- 14th, 20th, 25th, 35th, 49th 
	gen double bthmonthyr = (ym(year(bthdate)), (month(bthdate)))
	format bthmonthyr %tm 
	gen double bday25 = (ym(year(bthdate)+25), (month(bthdate)))
	gen double bday35 = (ym(year(bthdate)+35), (month(bthdate)))
	gen double bday49 = (ym(year(bthdate)+49), (month(bthdate)))
	gen double bday50 = (ym(year(bthdate)+50), (month(bthdate)))
	format bday25 bday35 bday49 bday50 %tm

	cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Outputs/Final - July 2024/"
	save DM_chless2000to2015.dta, replace 

	
//Monthly details
		
	//I merge the sample with the big long-format file containing monthly info on women - takes 1 hour!
	drop womsample 
	merge 1:m ID_DEMO_C using "/home/dmusni/PAPER 1 - FamTies, SES singmom/Data Files for Analysis/DM_finalfile_larger.dta"
	//Note: some individuals would have to be dropped because they had no partnership information, and would thus not be useful. How to know how many of these are individuals?? 
	//9,388 observations (or are these individuals?) not matched and hence dropped
	keep if _merge==3 
	drop _merge 
	//375,116,976 matched
	    	
	drop educ1991 educ2001 kids1991 kids2001 totalkids par1educ1991 par2educ1991 womsample unique 

	//I drop the periods I don't need 
	drop if yr<2000
	drop if yr==2015 & month>1 // 277,405,525 obs remaining 
	
	cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Outputs/Final - July 2024/"
	save DM_chlesslong2000to2015.dta, replace
			
	//Period (not of childbirth, but literally the years of analysis) 
	//Note: 2003 reimbursement law, 2007 single can access treatment law
	recode yr (min/2003 = 1 "up to 2003") (2004/2007 = 2 "04 to 07") (2008/max = 3 "08 onw"), gen(period)	
	tab period
	
//Making age groups 

	gen agemonthyr = ageyr
	replace agemonthyr = agemonthyr-1 if (month(bthdate)>month) //age according to month
	recode agemonthyr (13/19 = 1 "teen (14-19)") (20/24 = 2 "young (20-24)") (25/34 = 3 "middle (25-34)") ///
	                  (35/max = 4 "older (35+)"), gen(agegrp)
	recode agemonthyr (13/24 = 1 "<25") (25/34 = 2 "25 to 34") (35/max = 3 "35+"), gen(agegrp2)
	recode agemonthyr (min/23 = .) (24/29 = 1 "24 to 29") (30/34 = 2 "30 to 34") (35/39 = 3 "35 to 39") (40/max = 4 "40+"), gen(agegrp3)
	
	compress 
	
//Partnership variable - correction and making an alternative variable 
	
	//Correction for partnership -- living with coparent at beginning and end of year, but tagged as single, change to partnered. 	
	//Note: this only applies when coparent is identified, when coresidence with coparent is identified in y and y1, and 
	//if there was a birth in the year. This is a yearly correction. For other situations, 
	//the assumption that formation happens midyear is retained. 
	replace partstat = 1 if partstat==0 & fbthinyr==1 & cohabstart==1 & cohabnext==1 
	//not a lot of changes here
	
	//Checking partnerchange in months 
	//A lot of change in month 7 because for unidentified partner changes, I put it in midyear
	bysort ID_DEMO_C yr (month):  gen partchange = 1 if partstat[_n]!=partstat[1] & partstat[_n]!=partstat[_n-1] & partstat!=.
	*tab month if partchange==1
	
	//Trying it out with random changes in month -- NOTE: you can also try with putting the change at beginning or end
	gen newpartstat = partstat 
	gen ch7 = (month == 7 & partchange == 1) //month7 change
	bysort ID_DEMO_C yr (month): egen ch7sum = sum(ch7) //applying to all IDs in the year where there is change
	bysort ID_DEMO_C yr (month): gen random = ceil(12 * runiform()) if ch7sum==1
	bysort ID_DEMO_C yr (month): gen nmth = random if month==7
	bysort ID_DEMO_C yr (month): egen nmth2 = max(nmth)	
	//tagging the change
	bysort ID_DEMO_C yr (month): replace newpartstat = newpartstat[1] if month<nmth2 & ch7sum==1
	bysort ID_DEMO_C yr (month): replace newpartstat = newpartstat[_N] if month>=nmth2 & ch7sum==1
	//new partchange
	bysort ID_DEMO_C yr (month):  gen newpartchange = 1 if newpartstat[_n]!=newpartstat[1] & newpartstat[_n]!=partstat[_n-1] & newpartstat!=.
	tab month if newpartchange==1 //note that this produces MORE partnership changes than before. WHY?!
	drop ch7 ch7sum random nmth nmth2
	compress 
	//creating new singmom variable based on the adjustment 
	gen singmom2 = 1 if newpartstat==0 & tagfbth==1
	replace singmom2 = 0 if newpartstat==1 & tagfbth==1
	replace singmom2 = 99 if newpartstat==. & tagfbth==1
	tab1 singmom singmom2 
	tab singmom singmom2 //there wasn't a lot of change in the proportion of single moms with the adjustment -- still at around 12.50%
		
	//Partnered in the past 12 months?
	gen partbef = 0
	sort ID_DEMO_C (monthyr)
	forvalues x = 1/12 {
		bysort ID_DEMO_C (monthyr): replace partbef = 1 if partstat[_n-`x'] == 1    //this sets to 1 if there has been any partnership record in the past 12 months
}

	
//SES: Income variables 	
	
	//Individual income 
	merge m:1 ID_DEMO_C using "/home/dmusni/PAPER 1 - FamTies, SES singmom/Data Files for Analysis/DM_incomedata_v3.dta", ///
	keepusing(meanindinc_pre2004 meanindinc_post indinc2_* incomerank*)
	drop if _merge==2
	drop _merge 
	
	//for pre-2004, I took the mean of the midpoint of available incomes, then classified them with 10-15000 as the reference
	//for other missing, I used 15-20000 as the reference (0)
	
	//Assign to years
	sort ID_DEMO_C (monthyr)
				
		//Personal income - current year
		gen wominc_current = .
		forvalues x = 2004/2015 {
			  replace wominc_current = indinc2_`x' if yr==`x' & wominc_current==.
		}
		replace wominc_current = meanindinc_pre2004 if wominc_current==. & yr<=2003 //filling in missing for <2004
		replace wominc_current = meanindinc_post if wominc_current==. 
		replace wominc_current = 99 if wominc_current==.
		tab wominc_current		
					
		//Personal income - t-1
		gen wominc_less1 = .
		forvalues x = 2005/2015 {					//I start with 2005. If I put 2004, I won't have the 2003 data 
			  local y = `x'-1
			  replace wominc_less1 = indinc2_`y' if yr==`x' & wominc_less1==.
		}
		replace wominc_less1 = meanindinc_pre2004 if wominc_less1==. & yr-1<=2003 //filling in missing for <2004, note: year-1	
		replace wominc_less1 = meanindinc_post if wominc_less1==. 
		replace wominc_less1 = 99 if wominc_less1 == .
		tab wominc_less1
		
	drop indinc2_*
	compress
	
	//Rank of income sources 
	//Assign to years
	sort ID_DEMO_C (monthyr)
	
		//Personal income rank - current year
		gen womincrank_current = .
		forvalues x = 2004/2015 {
			  replace womincrank_current = incomerank`x' if yr==`x' & womincrank_current==.
		}
		replace womincrank_current = 99 if womincrank_current==.
		tab womincrank_current		
				
		//Personal income rank - t-1
		gen womincrank_less1 = .
		forvalues x = 2005/2015 {					//I start with 2005. If I put 2004, I won't have the 2003 data 
			  local y = `x'-1
			  replace womincrank_less1 = incomerank`y' if yr==`x' & womincrank_less1==.
		}
		replace womincrank_less1 = 99 if womincrank_less1 == .
		tab womincrank_less1
		
	drop incomerank*
	compress
	cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Outputs/Final - July 2024/"
	save DM_chlesslong2000to2015.dta, replace
	
	
//Dropping observations where nothing changes (in terms of partstat, proximity, education, income, agegroup - time varying variables)
						       
	bysort ID_DEMO_C (monthyr): gen change = ((partstat[_n]!=partstat[_n-1])    		/// partner change 
                                       | (newpartstat[_n]!=newpartstat[_n-1])           	/// partner change, alternative variable 
                                       | (proximity[_n]!=proximity[_n-1])   	         	/// proximity to parents  
                                       | (wominc_current[_n]!=wominc_current[_n-1])       	/// personal income 
                                       | (wominc_less1[_n]!=wominc_less1[_n-1])    		/// personal income lagged 
                                       | (womincrank_current[_n]!=womincrank_current[_n-1]) 	/// income source rank
				       | (womincrank_less1[_n]!=womincrank_less1[_n-1]) 	/// income source rank lagged
                                       | (agegrp[_n]!=agegrp[_n-1])) 				/// age group
                                       & _n!=1
		
	bysort ID_DEMO_C (monthyr): drop if change==0 & _n!=1 & tagfbth!=1    //keeping observations where there is a birth
	count 
	//I'm left with 15,3695,325 observations
	compress 

	cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Outputs/Final - July 2024/"
	save DM_compressed2000to2015.dta, replace
	
	
//Cleaning/preparing other variables 
	
	//Proximity -- coding unknown as separate variable. 
	//Missing happens either because: mom's res is unavailable (means she was not matched in the stock of that year) or both parents' res is missing 
	//Maybe they are dead, maybe they are not in Belgium. Leave this be for now.
	recode proximity (.=99)

	//Set date at the beginning of the episode 
	capture drop datebeg 
	bysort ID_DEMO_C (monthyr): gen datebeg = monthyr[_n-1]
	format datebeg %tm
	
	//Tagging women who are alive 
	gen alive = dthdate==.
	gen dthmth =  ym(year(dthdate), month(dthdate))
	format dthmth %tm
	replace alive = 1 if dthdate!=. & dthmth > monthyr

	//Variable for when the woman had already given birth to a first child
	bysort ID_DEMO_C (monthyr): gen whenfbth = monthyr if tagfbth == 1 
	bysort ID_DEMO_C (whenfbth): replace whenfbth = whenfbth[1]
	format whenfbth %tm
	gen alreadymom = 0
	replace alreadymom = 1 if monthyr > whenfbth //important not to include monthyr of fbth!

	sort ID_DEMO_C (monthyr)

	//Single mom, no partner identified 
	gen singmomnopart = .
	replace singmomnopart = 1 if singmom==1 & idcopar==""
	replace singmomnopart = 0 if singmom==1 & idcopar!=""

	//Ever a single mom
	gen eversingmom = 0  
	bysort ID_DEMO_C (singmom): replace eversingmom = singmom[1]

	//No births in the entire period
	gen nobth = 1 if firstbirth==. 
	
	//Dropping aged less than 25
	drop if agemonthyr<25 
			
	//Tag unique
	capture drop unique
	bysort ID_DEMO_C (monthyr): gen unique = _n == _N
	//1,852,103 unique 
	//Note: 1951 to 1990. 25 to 49 talaga (24 years)
	
	cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Outputs/Final - July 2024/"
	save DM_compressed2000to2015.dta, replace


	
	
****************************************************
**# Bookmark #2 Setting up data from 1995 to 2015 
****************************************************


cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Outputs/Final - July 2024/"

//Restrictions, sampling 

	//1995 to 2015, ages 25 to 49 (end on 50th bday) 
	
	//I start with all women who were 14 to 49 from 1995 to 2015 - I made this dataset before
	use "/home/dmusni/PAPER 1 - FamTies, SES singmom/DM_women14to49_larger.dta", clear //4,826,848 
	//Note: in this dataset, you're already missing women born in 1950!
	//This means, everyone has a chance to be 50 except those who were 49 in 1995. Because if born in 1946, they turn 49 that year.
	//Not a big problem becayse there are hardly any births after 45

	//I keep only women born between 1945 and 1990, because they would be 25 to 49 from 2000 to 2015
	gen yrborn = year(bthdate)
	drop if yrborn<1945  
	drop if yrborn>1990
	//3,979,289
	
	//I remove women with children born before 1995
	drop if firstbirth<1995 & firstbirth!=. // 2,460,191

	//I drop women who are dead before 1995
	drop if dthdate!=. & (year(dthdate) < 1995) // 2,457,597
	
	//I tag foreign-born women 
	gen foreignborn = bthcountry!="150" 
	tab foreignborn // 36%

	//I get key information for parents - sex and country of birth 
	rename ID_DEMO_C idwom
	forvalues x = 1/2 {
		rename idpar`x' ID_DEMO_C 
		merge m:1 ID_DEMO_C using "/mnt/DEMO_FAMILYTIES/t_2021_092_basis_c.dta", keepusing(cd_sex cd_cntry_bth)
		drop if _merge==2
		drop _merge
		gen p`x'mom = cd_sex==2
		gen p`x'dad = cd_sex==1
		gen p`x'foreign = cd_cntry_bth!="150"
		rename ID_DEMO_C idpar`x' 
		drop cd_sex cd_cntry_bth	
	}
	rename idwom ID_DEMO_C
	
	cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Outputs/Final - July 2024/"
	save DM_chless1995to2015.dta, replace 
	
//SES: Education - I take education as a static varibale, using detailed ISCED code 

	merge m:1 ID_DEMO_C using "/mnt/DEMO_FAMILYTIES/t_2021_092_c2011_c.dta", keepusing(CD_ISCED_DET)
	drop if _merge==2
	drop _merge 
	
	encode CD_ISCED_DET, gen(womedisced)
	recode womedisced (1/7 = 1 "Low - No dip, prim, low scdry") /// Code 0 10 20 21 22 23 24
	                  (8/17 = 2 "Medium - Upper scdry, post-sec non tert") /// Code 30 31 32 33 34 40 41 42 43 44
			  (18/21 = 3 "High1 - Short non-uni tert") /// Code 50 51 52 53
			  (22/26 = 4 "High2 - Long non-uni, grad. non-uni, university+") /// Code 54 55 56 57 60
			  (27 = 99 "Unknown"), gen(womedu2)
	recode womedu2 (. = 99)
	

//Creating other variables 
	
	//Cohort
	recode yrborn (min/1969 = 1  "<70s") (1970/1979 = 2 "70s") (1980/1989 = 3 "80s") (1990/max = 4 "90s+"), gen(cohort)
	recode cohort (1/2 = 1  "<80s") (3/4 = 2 "80s+"), gen(cohort2)
	recode yrborn (min/1959 = 1 "<60s") (1960/1969 = 2 "60s") (1970/1979 = 3 "70s") (1980/max = 4 "80s+"), gen(cohort3)
	recode cohort3 (1/2 = 1 "<70s") (3 = 2 "70s") (4 = 3 "80s+"), gen(cohort4)
	
	//Region of birth
	merge m:1 ID_DEMO_C using "/mnt/DEMO_FAMILYTIES/t_2021_092_basis_c.dta", keepusing(cd_refnis_bth)
	drop if _merge==2
	drop _merge 
	destring cd_refnis_bth, gen(refbth)
	recode refbth (11001/13053=1 "Flanders") (23002/24137=1) (31003/38025=1) (41002/46025=1) (71002/73109=1) ///
	              (25005/25124=2 "Wallonia") (51004/58004=2) (61003/64076=2) (81001/93090=2) (21001/21019=3 "Brussels"), gen(region)
	recode region (21204=3) (23001/25004=2) (31001/38028=1) (41001/46028=1) (51001/61002=2) (71001=1) //0.03% missing 
	recode region (.=99)
	tab region 
	compress
	recode region (99=98) if foreignborn==1 //foreignborn as separate 
	
	//birthdays (origin and exit) -- 14th, 20th, 25th, 35th, 49th, 50th 
	gen double bthmonthyr = (ym(year(bthdate)), (month(bthdate)))
	format bthmonthyr %tm 
	gen double bday25 = (ym(year(bthdate)+25), (month(bthdate)))
	gen double bday35 = (ym(year(bthdate)+35), (month(bthdate)))
	gen double bday49 = (ym(year(bthdate)+49), (month(bthdate)))
	gen double bday50 = (ym(year(bthdate)+50), (month(bthdate)))
	format bday25 bday35 bday49 bday50 %tm

	cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Outputs/Final - July 2024/"
	save DM_chless1995to2015.dta, replace 

	
//Monthly details

	//If you want to create a smaller sample
	*sample 25, by(yrborn bthcountry)   //getting 25% of sample by year of birth --left with 827,150 women
	*save DM_chless95_25.dta, replace 
		
	//I merge the sample with the big long-format file containing monthly info on women - 2 hours, 30 mins
	drop womsample 
	merge 1:m ID_DEMO_C using "/home/dmusni/PAPER 1 - FamTies, SES singmom/Data Files for Analysis/DM_finalfile_larger.dta
	//Note: some individuals would have to be dropped because they had no partnership information, and would thus not be useful. How to know how many of these are individuals?? 
	//14,209 dropped. Not sure if these are individuals or observations.
	keep if _merge==3 
	drop _merge    
	//remaining: 391,734,600 observations
	
	drop educ1991 educ2001 kids1991 kids2001 totalkids par1educ1991 par2educ1991 womsample unique 

	//I drop the periods I don't need 
	drop if yr<1995
	drop if yr==2015 & month>1 // 381,020,402 remaining
	
	compress 
	cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Outputs/Final - July 2024/"
	save DM_chlesslong1995to2015.dta, replace
	
	//Period (not of childbirth, but literally the years of analysis) 
	//Note: 2003 reimbursement law, 2007 single can access treatment law
	recode yr (min/2003 = 1 "up to 2003") (2004/2007 = 2 "04 to 07") (2008/max = 3 "08 onw"), gen(period)	
	tab period

//Making age groups 

	gen agemonthyr = ageyr
	replace agemonthyr = agemonthyr-1 if (month(bthdate)>month) //age according to month
	recode agemonthyr (13/19 = 1 "teen (14-19)") (20/24 = 2 "young (20-24)") (25/34 = 3 "middle (25-34)") ///
	                  (35/max = 4 "older (35+)"), gen(agegrp)
	recode agemonthyr (13/24 = 1 "<25") (25/34 = 2 "25 to 34") (35/max = 3 "35+"), gen(agegrp2)
	recode agemonthyr (min/23 = .) (24/29 = 1 "24 to 29") (30/34 = 2 "30 to 34") (35/39 = 3 "35 to 39") (40/max = 4 "40+"), gen(agegrp3)

	
//Partnership variable - correction and making an alternative variable 
	
	//Correction for partnership -- living with coparent at beginning and end of year, but tagged as single, change to partnered. 	
	//Note: this only applies when coparent is identified, when coresidence with coparent is identified in y and y1, and 
	//if there was a birth in the year. This is a yearly correction. For other situations, 
	//the assumption that formation happens midyear is retained. 
	replace partstat = 1 if partstat==0 & fbthinyr==1 & cohabstart==1 & cohabnext==1 
	//not a lot of changes here
	
	//Checking partnerchange in months 
	//A lot of change in month 7 because for unidentified partner changes, I put it in midyear
	bysort ID_DEMO_C yr (month):  gen partchange = 1 if partstat[_n]!=partstat[1] & partstat[_n]!=partstat[_n-1] & partstat!=.
	*tab month if partchange==1
	
	//Trying it out with random changes in month -- NOTE: you can also try with putting the change at beginning or end
	gen newpartstat = partstat 
	gen ch7 = (month == 7 & partchange == 1) //month7 change
	bysort ID_DEMO_C yr (month): egen ch7sum = sum(ch7) //applying to all IDs in the year where there is change
	bysort ID_DEMO_C yr (month): gen random = ceil(12 * runiform()) if ch7sum==1
	bysort ID_DEMO_C yr (month): gen nmth = random if month==7
	bysort ID_DEMO_C yr (month): egen nmth2 = max(nmth)	
	//tagging the change
	bysort ID_DEMO_C yr (month): replace newpartstat = newpartstat[1] if month<nmth2 & ch7sum==1
	bysort ID_DEMO_C yr (month): replace newpartstat = newpartstat[_N] if month>=nmth2 & ch7sum==1
	//new partchange
	bysort ID_DEMO_C yr (month):  gen newpartchange = 1 if newpartstat[_n]!=newpartstat[1] & newpartstat[_n]!=partstat[_n-1] & newpartstat!=.
	tab month if newpartchange==1 //note that this produces MORE partnership changes than before. WHY?!
	drop ch7 ch7sum random nmth nmth2
	compress 
	//creating new singmom variable based on the adjustment 
	gen singmom2 = 1 if newpartstat==0 & tagfbth==1
	replace singmom2 = 0 if newpartstat==1 & tagfbth==1
	replace singmom2 = 99 if newpartstat==. & tagfbth==1
	tab1 singmom singmom2 
	tab singmom singmom2 //there wasn't a lot of change in the proportion of single moms with the adjustment -- still at 14%
		
	//Partnered in the past 12 months?
	gen partbef = 0
	sort ID_DEMO_C (monthyr)
	forvalues x = 1/12 {
		bysort ID_DEMO_C (monthyr): replace partbef = 1 if partstat[_n-`x'] == 1    //this sets to 1 if there has been any partnership record in the past 12 months
}

	
//SES: Income variables 	
	
	//Individual income 
	merge m:1 ID_DEMO_C using "/home/dmusni/PAPER 1 - FamTies, SES singmom/Data Files for Analysis/DM_incomedata_v3.dta", ///
	keepusing(meanindinc_pre2004 meanindinc_post indinc2_* incomerank*)
	drop if _merge==2
	drop _merge 
	
	//for pre-2004, I took the mean of the midpoint of available incomes, then classified them with 10-15000 as the reference
	//for other missing, I used 15-20000 as the reference (0)
	
	//Assign to years
	sort ID_DEMO_C (monthyr)
				
		//Personal income - current year
		gen wominc_current = .
		forvalues x = 2004/2015 {
			  replace wominc_current = indinc2_`x' if yr==`x' & wominc_current==.
		}
		replace wominc_current = meanindinc_pre2004 if wominc_current==. & yr<=2003 //filling in missing for <2004
		replace wominc_current = meanindinc_post if wominc_current==. 
		replace wominc_current = 99 if wominc_current==.
		tab wominc_current		
					
		//Personal income - t-1
		gen wominc_less1 = .
		forvalues x = 2005/2015 {					//I start with 2005. If I put 2004, I won't have the 2003 data 
			  local y = `x'-1
			  replace wominc_less1 = indinc2_`y' if yr==`x' & wominc_less1==.
		}
		replace wominc_less1 = meanindinc_pre2004 if wominc_less1==. & yr-1<=2003 //filling in missing for <2004, note: year-1	
		replace wominc_less1 = meanindinc_post if wominc_less1==. 
		replace wominc_less1 = 99 if wominc_less1 == .
		tab wominc_less1
		
	drop indinc2_*
	compress
	
	//Rank of income sources 
	//Assign to years
	sort ID_DEMO_C (monthyr)
	
		//Personal income rank - current year
		gen womincrank_current = .
		forvalues x = 2004/2015 {
			  replace womincrank_current = incomerank`x' if yr==`x' & womincrank_current==.
		}
		replace womincrank_current = 99 if womincrank_current==.
		tab womincrank_current		
				
		//Personal income rank - t-1
		gen womincrank_less1 = .
		forvalues x = 2005/2015 {					//I start with 2005. If I put 2004, I won't have the 2003 data 
			  local y = `x'-1
			  replace womincrank_less1 = incomerank`y' if yr==`x' & womincrank_less1==.
		}
		replace womincrank_less1 = 99 if womincrank_less1 == .
		tab womincrank_less1
		
	drop incomerank*
	compress
	cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Outputs/Final - July 2024/"
	save DM_chlesslong1995to2015.dta, replace
	
//Dropping observations where nothing changes (in terms of partstat, proximity, education, income, agegroup - time varying variables)
						       
	bysort ID_DEMO_C (monthyr): gen change = ((partstat[_n]!=partstat[_n-1])    		 	/// partner change 
                                       | (newpartstat[_n]!=newpartstat[_n-1])           	/// partner change, alternative variable 
                                       | (proximity[_n]!=proximity[_n-1])   	         	/// proximity to parents  
                                       | (wominc_current[_n]!=wominc_current[_n-1])       	/// personal income 
                                       | (wominc_less1[_n]!=wominc_less1[_n-1])    			/// personal income lagged 
                                       | (womincrank_current[_n]!=womincrank_current[_n-1]) /// income source rank
				       | (womincrank_less1[_n]!=womincrank_less1[_n-1]) 	/// income source rank lagged
                                       | (agegrp[_n]!=agegrp[_n-1])) 					/// age group
                                       & _n!=1
		
	bysort ID_DEMO_C (monthyr): drop if change==0 & _n!=1 & tagfbth!=1    //keeping observations where there is a birth
	//I'm left with 18,100,122 observations (2,443,388 individuals)
	compress 

	cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Outputs/Final - July 2024/"
	save DM_compressed1995to2015.dta, replace
	
	
//Cleaning/preparing other variables 
	
	//Proximity -- coding unknown as separate variable. 
	//Missing happens either because: mom's res is unavailable (means she was not matched in the stock of that year) or both parents' res is missing 
	//Maybe they are dead, maybe they are not in Belgium. Leave this be for now.
	recode proximity (.=99)
	compress 

	//Set date at the beginning of the episode 
	capture drop datebeg 
	bysort ID_DEMO_C (monthyr): gen datebeg = monthyr[_n-1]
	format datebeg %tm
	
	//Tagging women who are alive 
	gen alive = dthdate==.
	gen dthmth =  ym(year(dthdate), month(dthdate))
	format dthmth %tm
	replace alive = 1 if dthdate!=. & dthmth > monthyr

	//Variable for when the woman had already given birth to a first child
	bysort ID_DEMO_C (monthyr): gen whenfbth = monthyr if tagfbth == 1 
	bysort ID_DEMO_C (whenfbth): replace whenfbth = whenfbth[1]
	format whenfbth %tm
	gen alreadymom = 0
	replace alreadymom = 1 if monthyr > whenfbth //important not to include monthyr of fbth!

	sort ID_DEMO_C (monthyr)

	//Single mom, no partner identified 
	gen singmomnopart = .
	replace singmomnopart = 1 if singmom==1 & idcopar==""
	replace singmomnopart = 0 if singmom==1 & idcopar!=""

	//Ever a single mom
	gen eversingmom = 0  
	bysort ID_DEMO_C (singmom): replace eversingmom = singmom[1]

	//No births in the entire period
	gen nobth = 1 if firstbirth==. 
	
	//Dropping aged less than 25
	drop if agemonthyr<25 
			
	//Tag unique
	capture drop unique
	bysort ID_DEMO_C (monthyr): gen unique = _n == _N
	//2,148,488 unique 

	cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Outputs/Final - July 2024/"
	save DM_compressed1995to2015.dta, replace


	
	
