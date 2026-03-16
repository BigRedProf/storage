using BigRedProf.Data.Core;

namespace BigRedProf.Storage.Core.Models
{
	[GeneratePackRat(StorageSchema.ThingStored)]
	public class ThingStored
	{
		#region properties
		[PackField(1, CoreSchema.Code)]
		public Code Key
		{
			get;
			set;
		} = default!;

		[PackField(2, CoreSchema.Code)]
		public Code Thing
		{
			get;
			set;
		} = default!;
		#endregion
	}
}

