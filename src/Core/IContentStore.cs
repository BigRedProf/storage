using BigRedProf.Data.Core;
using System;

namespace BigRedProf.Storage.Core
{
	public interface IContentStore
	{
		#region methods
		/// <summary>
		/// Stores something for later retrieval.
		/// </summary>
		/// <param name="thing">The thing to store.</param>
		/// <returns>
		/// The multihash of the thing which serves as the key for later retrieval.
		/// </returns>
		Multihash StoreSomething(Code thing);
		
		/// <summary>
		/// Retrieves something from storage.
		/// </summary>
		/// <param name="multihash">The multihash of the thing.</param>
		/// <returns>The thing.</returns>
		Code RetrieveSomething(Multihash multihash);
		
		/// <summary>
		/// Removes something from storage after which it can no longer
		/// be retrieved.
		/// </summary>
		/// <param name="key">The multihash the thing.</param>
		void RemoveSomething(Multihash key);
		#endregion
	}
}
