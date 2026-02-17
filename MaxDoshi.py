import pandas as pd
import matplotlib.pyplot as plt
import geopandas as gpd
#Full dataset with storm events from 2015-2025
counties = pd.read_csv("C:/Users/NYR73/OneDrive/Desktop/Data_Dive/team-market/Data/illinois_counties.csv")
year2025 = pd.read_csv("C:/Users/NYR73/OneDrive/Desktop/Data_Dive/team-market/Data/StormEvents_details-ftp_v1.0_d2025_c20250818.csv")
year2024 = pd.read_csv("C:/Users/NYR73/OneDrive/Desktop/Data_Dive/team-market/Data/StormEvents_details-ftp_v1.0_d2024_c20250818.csv")
year2023 = pd.read_csv("C:/Users/NYR73/OneDrive/Desktop/Data_Dive/team-market/Data/StormEvents_details-ftp_v1.0_d2023_c20250731.csv")
year2022 = pd.read_csv("C:/Users/NYR73/OneDrive/Desktop/Data_Dive/team-market/Data/StormEvents_details-ftp_v1.0_d2022_c20250721.csv")
year2021 = pd.read_csv("C:/Users/NYR73/OneDrive/Desktop/Data_Dive/team-market/Data/StormEvents_details-ftp_v1.0_d2021_c20250520.csv")
year2020 = pd.read_csv("C:/Users/NYR73/OneDrive/Desktop/Data_Dive/team-market/Data/StormEvents_details-ftp_v1.0_d2020_c20250702.csv")
year2019 = pd.read_csv("C:/Users/NYR73/OneDrive/Desktop/Data_Dive/team-market/Data/StormEvents_details-ftp_v1.0_d2019_c20250520.csv")
year2018 = pd.read_csv("C:/Users/NYR73/OneDrive/Desktop/Data_Dive/team-market/Data/StormEvents_details-ftp_v1.0_d2018_c20250520.csv")
year2017 = pd.read_csv("C:/Users/NYR73/OneDrive/Desktop/Data_Dive/team-market/Data/StormEvents_details-ftp_v1.0_d2017_c20250520.csv")
year2016 = pd.read_csv("C:/Users/NYR73/OneDrive/Desktop/Data_Dive/team-market/Data/StormEvents_details-ftp_v1.0_d2016_c20250818.csv")
year2015 = pd.read_csv("C:/Users/NYR73/OneDrive/Desktop/Data_Dive/team-market/Data/StormEvents_details-ftp_v1.0_d2015_c20250818.csv")
storm_full = pd.concat([year2015, year2016, year2017, year2018, year2019, year2020, year2021, year2022, year2023, year2024, year2025], ignore_index=True)

#Clean data so county names match 
counties['county'] = (
    counties['county']
    .str.replace('-', ' ', regex=False)                      
    .str.replace("dekalb", "DE KALB", case=False, regex=False)
    .str.replace("dupage", "DU PAGE", case=False, regex=False)
    .str.replace("lasalle", "LA SALLE", case=False, regex=False)
    .str.upper()
    .str.replace('st clair', 'ST. CLAIR', case=False, regex=False)  
                                           
)
#Select incident range
illinois = storm_full[storm_full["STATE"] == "ILLINOIS"]
illinois2 = illinois[(illinois["BEGIN_YEARMONTH"] >= 201510) &
                     (illinois["BEGIN_YEARMONTH"] <= 202510)]
#convert property and crop damage to floats
def convert_damage(value):
    if isinstance(value, str):
        value = value.upper().replace(',', '').strip()
        if value.endswith('K'):
            return int(float(value[:-1]) * 1000)
        elif value.endswith('M'):
            return int(float(value[:-1]) * 1_000_000)
        elif value.endswith('B'):
            return int(float(value[:-1]) * 1_000_000_000)
        else:
            return int(float(value))
    return value  

illinois2['DAMAGE_PROPERTY'] = illinois2['DAMAGE_PROPERTY'].apply(convert_damage)
illinois2['DAMAGE_CROPS'] = illinois2['DAMAGE_CROPS'].apply(convert_damage)
#Combine incidents with corresponding county data
merged = pd.merge(
    illinois2,
    counties,
    left_on='CZ_NAME',
    right_on='county',
    how='inner'  # or 'left' if you want to keep all storm events
)
#clean
merged_filled = merged.fillna(0)
#plot amount of incidents with property damage
damaging_incidents = merged_filled[merged_filled['DAMAGE_PROPERTY'] > 0]
incident_counts = damaging_incidents['county'].value_counts().sort_values(ascending=False)
plt.figure(figsize=(14, 6))
incident_counts.plot(kind='bar', color='skyblue')
plt.title('Number of Incidents with Property Damage > 0 by County')
plt.xlabel('County')
plt.ylabel('Number of Incidents')
plt.xticks(rotation=90)
plt.grid(axis='y', linestyle='--', linewidth=0.5)
plt.tight_layout()
plt.show()
#plot total amount of property damage by county
damage_totals = (
    merged_filled[merged_filled['DAMAGE_PROPERTY'] > 0]
    .groupby('county')['DAMAGE_PROPERTY']
    .sum()
    .reset_index(name='total_damage')
)
plt.figure(figsize=(14, 6))
plt.bar(damage_totals['county'], damage_totals['total_damage'], color='tomato')
plt.title('Total Property Damage by County')
plt.xlabel('County')
plt.ylabel('Total Property Damage ($)')
plt.xticks(rotation=90)
plt.grid(axis='y', linestyle='--', linewidth=0.5)
plt.tight_layout()
plt.show()
# plot amount of incidents by county 
incident_counts = merged_filled['county'].value_counts().sort_values(ascending=False)
plt.figure(figsize=(14, 6))
incident_counts.plot(kind='bar', color='skyblue')
plt.title('Number of Incidents by County')
plt.xlabel('County')
plt.ylabel('Number of Incidents')
plt.xticks(rotation=90)
plt.grid(axis='y', linestyle='--', linewidth=0.5)
plt.tight_layout()
plt.show()
