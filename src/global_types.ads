with Ada.Numerics.Discrete_Random;
package Global_Types is
   --  Enums
   type Product_Type is (Laptop, Telewizor, Pralka);

   --  Randomizer
   subtype Zakres is Integer range 1 .. 5;
   package Random is
      new Ada.Numerics.Discrete_Random (Zakres);

   subtype TruckDelay is Integer range 4 .. 20;
   package RandomTruckDelay is
      new Ada.Numerics.Discrete_Random (TruckDelay);

   --  Integers
   type Truck_Id is range 1 .. 100;
   type Robot_Id is range 1 .. 100;
   type Unloader_Id is range 1 .. 100;

   type Hub_Status is record
      Together : Natural;
      Max : Natural;
      Laptops : Natural;
      TVs : Natural;
      Washingmashines : Natural;
   end record;

   type Truck_Status is record
      ID : Truck_Id;
      Is_Unloading : Boolean;
      Waiting_Time : Natural;
      Remaining_Amount : Natural;
      Arrived : Boolean;
   end record;

   type Unloader_Status is record
      ID : Unloader_Id;
      Has_Delivery : Boolean;
      Remaining_Amount : Natural;
      Started : Boolean;
   end record;

   type Robot_Status is record
      ID : Robot_Id;
      Current_Amount : Natural;
      Battery_Value : Natural;
      Delivered : Natural;
      Is_Transporting : Boolean;
      Current_Product : Product_Type;
   end record;
   --  Arrays
   --  Constants
   Max_Hub_Capacity : constant Natural := 100;
   Max_Truck_Waiting_Time : constant Natural := 20;
   Max_Battery : constant Natural := 100;
   Low_Battery_Threshold : constant Natural := 20;
   Battery_Cost_Per_Stage : constant Natural := 5;
   Max_Charging_Time : Natural := 10;
   Report_Time : Duration := 5.0;
end Global_Types;