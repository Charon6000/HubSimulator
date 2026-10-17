with Truck;
with Global_Types;
use Global_Types;

package Unloading is
   task type Unloading_Task (ID : Unloader_Id; Hand_Size : Positive) is
      entry New_Delivery (New_Delivery : Truck.Truck_Access);
      entry Take (Max_Amount : Positive; Amount_Taken : out Natural; Finished : out Boolean);
      entry GetStatus (OutStatus : out Unloader_Status);
      entry Kill;
   end Unloading_Task;
   type Unloading_Access is access all Unloading_Task;
end Unloading;