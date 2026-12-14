class AppliancePreset {
  final String name;
  final double estimatedWatts;
  final double minWatts;
  final double maxWatts;
  final String category;

  AppliancePreset({
    required this.name,
    required this.estimatedWatts,
    required this.minWatts,
    required this.maxWatts,
    required this.category,
  });
}

// Complete 162-item Appliance Database based on PEC 2017 List of Appliance Ratings
final List> updatedPresets = [
  // BATHROOM & PERSONAL CARE (5)
  {'category': 'Bathroom & Personal Care', 'appliance_name': 'Hair Dryer', 'preset_wattage': 1500.0, 'min_wattage': 1000.0, 'max_wattage': 2000.0},
  {'category': 'Bathroom & Personal Care', 'appliance_name': 'Hair Straightener / Curling Iron', 'preset_wattage': 100.0, 'min_wattage': 40.0, 'max_wattage': 300.0},
  {'category': 'Bathroom & Personal Care', 'appliance_name': 'Instant Single-Point Water Heater', 'preset_wattage': 3500.0, 'min_wattage': 3000.0, 'max_wattage': 4500.0},
  {'category': 'Bathroom & Personal Care', 'appliance_name': 'Shower Heater with Pump', 'preset_wattage': 4000.0, 'min_wattage': 3500.0, 'max_wattage': 5000.0},
  {'category': 'Bathroom & Personal Care', 'appliance_name': 'Storage Multipoint Water Heater', 'preset_wattage': 2000.0, 'min_wattage': 1500.0, 'max_wattage': 3000.0},

  // COOLING & AIR CONDITIONING (21)
  {'category': 'Cooling & Air Conditioning', 'appliance_name': '0.5 HP Window Air Conditioner', 'preset_wattage': 373.0, 'min_wattage': 300.0, 'max_wattage': 450.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': '0.75 HP Air Conditioner Conventional', 'preset_wattage': 560.0, 'min_wattage': 500.0, 'max_wattage': 650.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': '0.75 HP Air Conditioner Inverter', 'preset_wattage': 560.0, 'min_wattage': 400.0, 'max_wattage': 650.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': '0.75 HP Window Air Conditioner', 'preset_wattage': 560.0, 'min_wattage': 500.0, 'max_wattage': 650.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': '1.0 HP Air Conditioner Conventional', 'preset_wattage': 746.0, 'min_wattage': 700.0, 'max_wattage': 850.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': '1.0 HP Air Conditioner Inverter', 'preset_wattage': 746.0, 'min_wattage': 550.0, 'max_wattage': 800.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': '1.0 HP Split-Type AC', 'preset_wattage': 746.0, 'min_wattage': 600.0, 'max_wattage': 850.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': '1.0 HP Window Air Conditioner', 'preset_wattage': 746.0, 'min_wattage': 700.0, 'max_wattage': 850.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': '1.5 HP Air Conditioner Conventional', 'preset_wattage': 1119.0, 'min_wattage': 1000.0, 'max_wattage': 1300.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': '1.5 HP Air Conditioner Inverter', 'preset_wattage': 1119.0, 'min_wattage': 850.0, 'max_wattage': 1200.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': '1.5 HP Split-Type AC', 'preset_wattage': 1119.0, 'min_wattage': 900.0, 'max_wattage': 1250.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': '2.0 HP Air Conditioner Inverter', 'preset_wattage': 1492.0, 'min_wattage': 1150.0, 'max_wattage': 1600.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': '2.0 HP Split-Type AC', 'preset_wattage': 1492.0, 'min_wattage': 1200.0, 'max_wattage': 1650.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': 'Bathroom Exhaust Fan', 'preset_wattage': 25.0, 'min_wattage': 15.0, 'max_wattage': 37.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': 'Ceiling Fan', 'preset_wattage': 75.0, 'min_wattage': 50.0, 'max_wattage': 93.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': 'DC Inverter Fan', 'preset_wattage': 25.0, 'min_wattage': 10.0, 'max_wattage': 37.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': 'Desk Fan', 'preset_wattage': 45.0, 'min_wattage': 30.0, 'max_wattage': 62.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': 'Evaporative Air Cooler', 'preset_wattage': 100.0, 'min_wattage': 65.0, 'max_wattage': 149.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': 'Kitchen Exhaust Fan', 'preset_wattage': 45.0, 'min_wattage': 30.0, 'max_wattage': 62.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': 'Stand Fan / Orbit Fan', 'preset_wattage': 62.0, 'min_wattage': 45.0, 'max_wattage': 75.0},
  {'category': 'Cooling & Air Conditioning', 'appliance_name': 'Wall Fan', 'preset_wattage': 55.0, 'min_wattage': 40.0, 'max_wattage': 65.0},

  // E-MOBILITY CHARGING (HOME) (3)
  {'category': 'E-Mobility Charging (Home)', 'appliance_name': 'E-Bike / E-Scooter Charger', 'preset_wattage': 200.0, 'min_wattage': 100.0, 'max_wattage': 350.0},
  {'category': 'E-Mobility Charging (Home)', 'appliance_name': 'EV Level 1 Charger', 'preset_wattage': 1840.0, 'min_wattage': 1380.0, 'max_wattage': 1900.0},
  {'category': 'E-Mobility Charging (Home)', 'appliance_name': 'EV Level 2 Wallbox Charger', 'preset_wattage': 7360.0, 'min_wattage': 3680.0, 'max_wattage': 7360.0},

  // ENTERTAINMENT & WORK FROM HOME (14)
  {'category': 'Entertainment & Work From Home', 'appliance_name': '32-Inch LED TV', 'preset_wattage': 50.0, 'min_wattage': 40.0, 'max_wattage': 65.0},
  {'category': 'Entertainment & Work From Home', 'appliance_name': '55-Inch Smart LED TV', 'preset_wattage': 110.0, 'min_wattage': 70.0, 'max_wattage': 160.0},
  {'category': 'Entertainment & Work From Home', 'appliance_name': '65-Inch to 75-Inch 4K Smart TV', 'preset_wattage': 180.0, 'min_wattage': 120.0, 'max_wattage': 250.0},
  {'category': 'Entertainment & Work From Home', 'appliance_name': '85-Inch 8K Premium TV', 'preset_wattage': 375.0, 'min_wattage': 300.0, 'max_wattage': 450.0},
  {'category': 'Entertainment & Work From Home', 'appliance_name': 'Desktop Computer', 'preset_wattage': 200.0, 'min_wattage': 150.0, 'max_wattage': 250.0},
  {'category': 'Entertainment & Work From Home', 'appliance_name': 'Gaming Desktop', 'preset_wattage': 600.0, 'min_wattage': 400.0, 'max_wattage': 750.0},
  {'category': 'Entertainment & Work From Home', 'appliance_name': 'Laptop Computer', 'preset_wattage': 65.0, 'min_wattage': 45.0, 'max_wattage': 90.0},
  {'category': 'Entertainment & Work From Home', 'appliance_name': 'Multimedia Projector', 'preset_wattage': 275.0, 'min_wattage': 200.0, 'max_wattage': 350.0},
  {'category': 'Entertainment & Work From Home', 'appliance_name': 'Nintendo Switch', 'preset_wattage': 15.0, 'min_wattage': 10.0, 'max_wattage': 18.0},
  {'category': 'Entertainment & Work From Home', 'appliance_name': 'Older Gen Console', 'preset_wattage': 120.0, 'min_wattage': 90.0, 'max_wattage': 160.0},
  {'category': 'Entertainment & Work From Home', 'appliance_name': 'PlayStation 5 / Xbox Series X', 'preset_wattage': 180.0, 'min_wattage': 150.0, 'max_wattage': 210.0},
  {'category': 'Entertainment & Work From Home', 'appliance_name': 'Soundbar / Home Theater System', 'preset_wattage': 100.0, 'min_wattage': 50.0, 'max_wattage': 300.0},
  {'category': 'Entertainment & Work From Home', 'appliance_name': 'Videoke / Karaoke Machine', 'preset_wattage': 250.0, 'min_wattage': 150.0, 'max_wattage': 400.0},
  {'category': 'Entertainment & Work From Home', 'appliance_name': 'Wi-Fi Router / Modem', 'preset_wattage': 12.0, 'min_wattage': 10.0, 'max_wattage': 15.0},

  // GARAGE, DIY & POWER TOOLS (5)
  {'category': 'Garage, DIY & Power Tools', 'appliance_name': 'Angle Grinder', 'preset_wattage': 746.0, 'min_wattage': 600.0, 'max_wattage': 900.0},
  {'category': 'Garage, DIY & Power Tools', 'appliance_name': 'Cordless Tool Battery Charger', 'preset_wattage': 65.0, 'min_wattage': 40.0, 'max_wattage': 90.0},
  {'category': 'Garage, DIY & Power Tools', 'appliance_name': 'Electric Pressure Washer', 'preset_wattage': 1492.0, 'min_wattage': 1300.0, 'max_wattage': 1865.0},
  {'category': 'Garage, DIY & Power Tools', 'appliance_name': 'Handheld Corded Drill', 'preset_wattage': 560.0, 'min_wattage': 450.0, 'max_wattage': 746.0},
  {'category': 'Garage, DIY & Power Tools', 'appliance_name': 'Soldering Iron', 'preset_wattage': 45.0, 'min_wattage': 30.0, 'max_wattage': 60.0},

  // HEALTH, WELLNESS & COMFORT (7)
  {'category': 'Health, Wellness & Comfort', 'appliance_name': 'Air Purifier', 'preset_wattage': 45.0, 'min_wattage': 30.0, 'max_wattage': 60.0},
  {'category': 'Health, Wellness & Comfort', 'appliance_name': 'Dehumidifier', 'preset_wattage': 373.0, 'min_wattage': 250.0, 'max_wattage': 450.0},
  {'category': 'Health, Wellness & Comfort', 'appliance_name': 'Electric Heating Pad / Hot Compress', 'preset_wattage': 50.0, 'min_wattage': 40.0, 'max_wattage': 60.0},
  {'category': 'Health, Wellness & Comfort', 'appliance_name': 'Handheld Body Massager', 'preset_wattage': 20.0, 'min_wattage': 15.0, 'max_wattage': 30.0},
  {'category': 'Health, Wellness & Comfort', 'appliance_name': 'Humidifier', 'preset_wattage': 30.0, 'min_wattage': 20.0, 'max_wattage': 40.0},
  {'category': 'Health, Wellness & Comfort', 'appliance_name': 'Massage Chair', 'preset_wattage': 149.0, 'min_wattage': 100.0, 'max_wattage': 200.0},
  {'category': 'Health, Wellness & Comfort', 'appliance_name': 'Nebulizer', 'preset_wattage': 75.0, 'min_wattage': 60.0, 'max_wattage': 110.0},

  // HOME CONTENT CREATION & ACCENT LIGHTING (3)
  {'category': 'Home Content Creation & Accent Lighting', 'appliance_name': 'Festoon String Lights', 'preset_wattage': 50.0, 'min_wattage': 30.0, 'max_wattage': 75.0},
  {'category': 'Home Content Creation & Accent Lighting', 'appliance_name': 'Photography LED Softbox Light Panel', 'preset_wattage': 100.0, 'min_wattage': 60.0, 'max_wattage': 150.0},
  {'category': 'Home Content Creation & Accent Lighting', 'appliance_name': 'Studio LED Ring Light', 'preset_wattage': 40.0, 'min_wattage': 24.0, 'max_wattage': 65.0},

  // HOME OFFICE & UTILITIES (5)
  {'category': 'Home Office & Utilities', 'appliance_name': 'Inkjet Printer', 'preset_wattage': 20.0, 'min_wattage': 15.0, 'max_wattage': 30.0},
  {'category': 'Home Office & Utilities', 'appliance_name': 'Laminating Machine', 'preset_wattage': 450.0, 'min_wattage': 300.0, 'max_wattage': 650.0},
  {'category': 'Home Office & Utilities', 'appliance_name': 'Laser Printer', 'preset_wattage': 550.0, 'min_wattage': 400.0, 'max_wattage': 750.0},
  {'category': 'Home Office & Utilities', 'appliance_name': 'Money Counting Machine', 'preset_wattage': 60.0, 'min_wattage': 40.0, 'max_wattage': 80.0},
  {'category': 'Home Office & Utilities', 'appliance_name': 'Paper Shredder', 'preset_wattage': 200.0, 'min_wattage': 150.0, 'max_wattage': 250.0},

  // KITCHEN & COOKING (25)
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Automatic Dishwasher', 'preset_wattage': 1800.0, 'min_wattage': 1200.0, 'max_wattage': 2400.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Blender / Food Processor', 'preset_wattage': 450.0, 'min_wattage': 300.0, 'max_wattage': 600.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Built-In Electric Convection Oven', 'preset_wattage': 3000.0, 'min_wattage': 2500.0, 'max_wattage': 3500.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Built-In Induction Cooktop', 'preset_wattage': 5000.0, 'min_wattage': 3000.0, 'max_wattage': 7000.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Chest Freezer', 'preset_wattage': 225.0, 'min_wattage': 150.0, 'max_wattage': 300.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Countertop Ice Maker', 'preset_wattage': 150.0, 'min_wattage': 120.0, 'max_wattage': 200.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Electric Kettle / Airpot', 'preset_wattage': 1800.0, 'min_wattage': 1500.0, 'max_wattage': 2200.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Electric Oven', 'preset_wattage': 1800.0, 'min_wattage': 1500.0, 'max_wattage': 2200.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Food Waste Disposer', 'preset_wattage': 560.0, 'min_wattage': 373.0, 'max_wattage': 746.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Induction Cooker', 'preset_wattage': 1800.0, 'min_wattage': 1500.0, 'max_wattage': 2100.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Microwave Oven', 'preset_wattage': 1200.0, 'min_wattage': 800.0, 'max_wattage': 1500.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Range Hood', 'preset_wattage': 149.0, 'min_wattage': 100.0, 'max_wattage': 250.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Refrigerator Standard 1-Door', 'preset_wattage': 125.0, 'min_wattage': 100.0, 'max_wattage': 150.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Refrigerator Two-Door Inverter', 'preset_wattage': 110.0, 'min_wattage': 80.0, 'max_wattage': 130.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Rice Cooker 10 cups', 'preset_wattage': 700.0, 'min_wattage': 550.0, 'max_wattage': 800.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Rice Cooker 16 cups', 'preset_wattage': 1000.0, 'min_wattage': 900.0, 'max_wattage': 1100.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Rice Cooker 5 cups', 'preset_wattage': 450.0, 'min_wattage': 400.0, 'max_wattage': 500.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Rice Cooker 6 cups', 'preset_wattage': 500.0, 'min_wattage': 400.0, 'max_wattage': 600.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Rice Cooker 8 cups', 'preset_wattage': 600.0, 'min_wattage': 500.0, 'max_wattage': 650.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Rice Cooker Large', 'preset_wattage': 850.0, 'min_wattage': 700.0, 'max_wattage': 1000.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Rice Cooker Small', 'preset_wattage': 500.0, 'min_wattage': 400.0, 'max_wattage': 650.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Side-by-Side Inverter Refrigerator', 'preset_wattage': 200.0, 'min_wattage': 150.0, 'max_wattage': 250.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Small Rice Cooker 3 cups', 'preset_wattage': 300.0, 'min_wattage': 250.0, 'max_wattage': 350.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Water Dispenser', 'preset_wattage': 500.0, 'min_wattage': 450.0, 'max_wattage': 550.0},
  {'category': 'Kitchen & Cooking', 'appliance_name': 'Wine Cooler / Chiller', 'preset_wattage': 93.0, 'min_wattage': 70.0, 'max_wattage': 120.0},

  // LAUNDRY & CLEANING (5)
  {'category': 'Laundry & Cleaning', 'appliance_name': 'Fully Automatic Top-Load Washer', 'preset_wattage': 497.0, 'min_wattage': 373.0, 'max_wattage': 600.0},
  {'category': 'Laundry & Cleaning', 'appliance_name': 'Tumble Clothes Dryer', 'preset_wattage': 3000.0, 'min_wattage': 2000.0, 'max_wattage': 4000.0},
  {'category': 'Laundry & Cleaning', 'appliance_name': 'Twin Tub Washing Machine Spin Dryer', 'preset_wattage': 187.0, 'min_wattage': 149.0, 'max_wattage': 220.0},
  {'category': 'Laundry & Cleaning', 'appliance_name': 'Twin Tub Washing Machine Wash Motor', 'preset_wattage': 373.0, 'min_wattage': 300.0, 'max_wattage': 450.0},
  {'category': 'Laundry & Cleaning', 'appliance_name': 'Vacuum Cleaner', 'preset_wattage': 1119.0, 'min_wattage': 746.0, 'max_wattage': 1492.0},

  // LEGACY & OLDER RESIDENTIAL LIGHTING (1)
  {'category': 'Legacy & Older Residential Lighting', 'appliance_name': 'Old Magnetic Ballast Fluorescent Tube', 'preset_wattage': 60.0, 'min_wattage': 60.0, 'max_wattage': 60.0},

  // LIGHTING & HOUSEHOLD UTILITIES (28)
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'Domestic Water Pump 0.5 HP', 'preset_wattage': 373.0, 'min_wattage': 300.0, 'max_wattage': 450.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'Domestic Water Pump 1.0 HP', 'preset_wattage': 746.0, 'min_wattage': 700.0, 'max_wattage': 850.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'Fiber Optic Star Ceiling Light Engine', 'preset_wattage': 30.0, 'min_wattage': 16.0, 'max_wattage': 45.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'Filament LED Vintage Bulb', 'preset_wattage': 6.0, 'min_wattage': 4.0, 'max_wattage': 8.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'Landscape LED Garden Spike Light', 'preset_wattage': 5.0, 'min_wattage': 3.0, 'max_wattage': 7.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'LED Bollard Light', 'preset_wattage': 10.0, 'min_wattage': 7.0, 'max_wattage': 12.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'LED Bulb 12W-15W', 'preset_wattage': 13.0, 'min_wattage': 12.0, 'max_wattage': 15.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'LED Bulb 3W', 'preset_wattage': 3.0, 'min_wattage': 3.0, 'max_wattage': 3.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'LED Bulb 5W', 'preset_wattage': 5.0, 'min_wattage': 5.0, 'max_wattage': 5.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'LED Bulb 7W', 'preset_wattage': 7.0, 'min_wattage': 7.0, 'max_wattage': 7.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'LED Bulb 9W-12W', 'preset_wattage': 11.0, 'min_wattage': 9.0, 'max_wattage': 12.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'LED Downlight 4in', 'preset_wattage': 8.0, 'min_wattage': 6.0, 'max_wattage': 9.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'LED Downlight 6in', 'preset_wattage': 15.0, 'min_wattage': 12.0, 'max_wattage': 18.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'LED Strip Lights', 'preset_wattage': 40.0, 'min_wattage': 24.0, 'max_wattage': 60.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'LED T8 Tube Light', 'preset_wattage': 20.0, 'min_wattage': 18.0, 'max_wattage': 22.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'LED Track Light', 'preset_wattage': 12.0, 'min_wattage': 7.0, 'max_wattage': 15.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'Mosquito Zapper Fly Trap', 'preset_wattage': 15.0, 'min_wattage': 6.0, 'max_wattage': 20.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'Motion-Sensor LED Night Light', 'preset_wattage': 1.0, 'min_wattage': 0.5, 'max_wattage': 1.5},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'Outdoor LED Floodlight', 'preset_wattage': 60.0, 'min_wattage': 30.0, 'max_wattage': 100.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'Outdoor LED Floodlight Small', 'preset_wattage': 25.0, 'min_wattage': 20.0, 'max_wattage': 30.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'Rechargeable Emergency Light', 'preset_wattage': 10.0, 'min_wattage': 5.0, 'max_wattage': 15.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'Smart LED Bulb', 'preset_wattage': 10.0, 'min_wattage': 8.0, 'max_wattage': 12.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'Smart RGB LED Strip Lights', 'preset_wattage': 40.0, 'min_wattage': 30.0, 'max_wattage': 48.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'Swimming Pool Under-Water LED Light', 'preset_wattage': 25.0, 'min_wattage': 12.0, 'max_wattage': 35.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'T8 LED Tube Light 2ft', 'preset_wattage': 10.0, 'min_wattage': 9.0, 'max_wattage': 10.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'T8 LED Tube Light 4ft', 'preset_wattage': 20.0, 'min_wattage': 18.0, 'max_wattage': 22.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'Under-Cabinet LED Bar Light', 'preset_wattage': 8.0, 'min_wattage': 5.0, 'max_wattage': 10.0},
  {'category': 'Lighting & Household Utilities', 'appliance_name': 'Wall-Mounted LED Bulkhead Light', 'preset_wattage': 12.0, 'min_wattage': 10.0, 'max_wattage': 15.0},

  // MISCELLANEOUS DEVICE CHARGERS (5)
  {'category': 'Miscellaneous Device Chargers', 'appliance_name': 'Mobile Phone Fast Charger', 'preset_wattage': 30.0, 'min_wattage': 18.0, 'max_wattage': 65.0},
  {'category': 'Miscellaneous Device Chargers', 'appliance_name': 'Power Bank', 'preset_wattage': 15.0, 'min_wattage': 10.0, 'max_wattage': 22.5},
  {'category': 'Miscellaneous Device Chargers', 'appliance_name': 'Rechargeable Mini Handheld Fan', 'preset_wattage': 5.0, 'min_wattage': 3.0, 'max_wattage': 8.0},
  {'category': 'Miscellaneous Device Chargers', 'appliance_name': 'Smart Watch / Fitness Band Charger', 'preset_wattage': 5.0, 'min_wattage': 3.0, 'max_wattage': 5.0},
  {'category': 'Miscellaneous Device Chargers', 'appliance_name': 'Tablet Charger', 'preset_wattage': 20.0, 'min_wattage': 15.0, 'max_wattage': 30.0},

  // OUTDOOR & POOL (2)
  {'category': 'Outdoor & Pool', 'appliance_name': 'Pool Filtration System', 'preset_wattage': 1119.0, 'min_wattage': 746.0, 'max_wattage': 1865.0},
  {'category': 'Outdoor & Pool', 'appliance_name': 'Pool Pump', 'preset_wattage': 746.0, 'min_wattage': 560.0, 'max_wattage': 1119.0},

  // SENIOR CARE & MEDICAL HOME APPLIANCES (4)
  {'category': 'Senior Care & Medical Home Appliances', 'appliance_name': 'Anti-Decubitus Air Mattress Pump', 'preset_wattage': 12.0, 'min_wattage': 7.0, 'max_wattage': 15.0},
  {'category': 'Senior Care & Medical Home Appliances', 'appliance_name': 'CPAP / BIPAP Machine', 'preset_wattage': 50.0, 'min_wattage': 30.0, 'max_wattage': 75.0},
  {'category': 'Senior Care & Medical Home Appliances', 'appliance_name': 'Electric Hospital Bed', 'preset_wattage': 149.0, 'min_wattage': 100.0, 'max_wattage': 200.0},
  {'category': 'Senior Care & Medical Home Appliances', 'appliance_name': 'Oxygen Concentrator', 'preset_wattage': 373.0, 'min_wattage': 350.0, 'max_wattage': 560.0},

  // SMALL KITCHEN APPLIANCES (11)
  {'category': 'Small Kitchen Appliances', 'appliance_name': 'Bread Toaster', 'preset_wattage': 900.0, 'min_wattage': 800.0, 'max_wattage': 1000.0},
  {'category': 'Small Kitchen Appliances', 'appliance_name': 'Coffee Maker', 'preset_wattage': 700.0, 'min_wattage': 550.0, 'max_wattage': 900.0},
  {'category': 'Small Kitchen Appliances', 'appliance_name': 'Electric Ice Cream Maker', 'preset_wattage': 30.0, 'min_wattage': 15.0, 'max_wattage': 50.0},
  {'category': 'Small Kitchen Appliances', 'appliance_name': 'Espresso Machine', 'preset_wattage': 1250.0, 'min_wattage': 1100.0, 'max_wattage': 1450.0},
  {'category': 'Small Kitchen Appliances', 'appliance_name': 'Food Steamer', 'preset_wattage': 650.0, 'min_wattage': 450.0, 'max_wattage': 800.0},
  {'category': 'Small Kitchen Appliances', 'appliance_name': 'Hand Mixer', 'preset_wattage': 187.0, 'min_wattage': 149.0, 'max_wattage': 250.0},
  {'category': 'Small Kitchen Appliances', 'appliance_name': 'Juicer', 'preset_wattage': 560.0, 'min_wattage': 373.0, 'max_wattage': 746.0},
  {'category': 'Small Kitchen Appliances', 'appliance_name': 'Sandwich Maker / Panini Press', 'preset_wattage': 900.0, 'min_wattage': 700.0, 'max_wattage': 1200.0},
  {'category': 'Small Kitchen Appliances', 'appliance_name': 'Slow Cooker / Crockpot', 'preset_wattage': 150.0, 'min_wattage': 100.0, 'max_wattage': 200.0},
  {'category': 'Small Kitchen Appliances', 'appliance_name': 'Stand Mixer', 'preset_wattage': 373.0, 'min_wattage': 250.0, 'max_wattage': 497.0},
  {'category': 'Small Kitchen Appliances', 'appliance_name': 'Waffle Maker', 'preset_wattage': 1000.0, 'min_wattage': 800.0, 'max_wattage': 1200.0},

  // SMART HOME & SECURITY (5)
  {'category': 'Smart Home & Security', 'appliance_name': 'CCTV NVR/DVR System', 'preset_wattage': 60.0, 'min_wattage': 30.0, 'max_wattage': 90.0},
  {'category': 'Smart Home & Security', 'appliance_name': 'Robotic Vacuum Cleaner', 'preset_wattage': 45.0, 'min_wattage': 30.0, 'max_wattage': 60.0},
  {'category': 'Smart Home & Security', 'appliance_name': 'Smart CCTV Camera', 'preset_wattage': 8.0, 'min_wattage': 5.0, 'max_wattage': 12.0},
  {'category': 'Smart Home & Security', 'appliance_name': 'Smart Door Lock', 'preset_wattage': 6.0, 'min_wattage': 3.0, 'max_wattage': 10.0},
  {'category': 'Smart Home & Security', 'appliance_name': 'Smart Video Doorbell', 'preset_wattage': 8.0, 'min_wattage': 5.0, 'max_wattage': 10.0},

  // SPECIALTY CARE & HOBBY (5)
  {'category': 'Specialty Care & Hobby', 'appliance_name': 'Aquarium Heater', 'preset_wattage': 150.0, 'min_wattage': 50.0, 'max_wattage': 300.0},
  {'category': 'Specialty Care & Hobby', 'appliance_name': 'Aquarium Water Pump & Filter', 'preset_wattage': 25.0, 'min_wattage': 10.0, 'max_wattage': 40.0},
  {'category': 'Specialty Care & Hobby', 'appliance_name': 'Hydroponic Grow Lights', 'preset_wattage': 100.0, 'min_wattage': 50.0, 'max_wattage': 200.0},
  {'category': 'Specialty Care & Hobby', 'appliance_name': 'Pet Water Fountain', 'preset_wattage': 3.0, 'min_wattage': 2.0, 'max_wattage': 5.0},
  {'category': 'Specialty Care & Hobby', 'appliance_name': 'Sewing Machine', 'preset_wattage': 75.0, 'min_wattage': 50.0, 'max_wattage': 100.0},

  // VINTAGE & RETRO HOUSEHOLD APPLIANCES (8)
  {'category': 'Vintage & Retro Household Appliances', 'appliance_name': 'CFL Spiral Bulb', 'preset_wattage': 18.0, 'min_wattage': 11.0, 'max_wattage': 26.0},
  {'category': 'Vintage & Retro Household Appliances', 'appliance_name': 'CRT TV 21-inch', 'preset_wattage': 100.0, 'min_wattage': 80.0, 'max_wattage': 120.0},
  {'category': 'Vintage & Retro Household Appliances', 'appliance_name': 'CRT TV 29-inch', 'preset_wattage': 175.0, 'min_wattage': 150.0, 'max_wattage': 200.0},
  {'category': 'Vintage & Retro Household Appliances', 'appliance_name': 'Fluorescent Tube Light with Ballast', 'preset_wattage': 35.0, 'min_wattage': 30.0, 'max_wattage': 40.0},
  {'category': 'Vintage & Retro Household Appliances', 'appliance_name': 'Incandescent Light Bulb', 'preset_wattage': 60.0, 'min_wattage': 40.0, 'max_wattage': 100.0},
  {'category': 'Vintage & Retro Household Appliances', 'appliance_name': 'VHS/VCD/DVD Player', 'preset_wattage': 20.0, 'min_wattage': 15.0, 'max_wattage': 25.0},
  {'category': 'Vintage & Retro Household Appliances', 'appliance_name': 'Vintage Halogen Floodlight Torch', 'preset_wattage': 1000.0, 'min_wattage': 500.0, 'max_wattage': 1500.0},
  {'category': 'Vintage & Retro Household Appliances', 'appliance_name': 'Vintage Sewing Machine Motor', 'preset_wattage': 93.0, 'min_wattage': 75.0, 'max_wattage': 100.0},
];

// Bridge for OnboardingDevicesScreen & Range Slider UI
final List<AppliancePreset> commonAppliances = updatedPresets
    .map((e) => AppliancePreset(
          name: e['appliance_name'] as String,
          estimatedWatts: (e['preset_wattage'] as num).toDouble(),
          minWatts: (e['min_wattage'] as num).toDouble(),
          maxWatts: (e['max_wattage'] as num).toDouble(),
          category: e['category'] as String,
        ))
    .toList();
