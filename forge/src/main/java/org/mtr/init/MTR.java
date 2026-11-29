package org.mtr.init;

import net.minecraftforge.api.distmarker.Dist;
import net.minecraftforge.fml.DistExecutor;
import net.minecraftforge.fml.common.Mod;
import org.mtr.mod.Init;

@Mod(Init.MOD_ID)
public final class MTR {

	public MTR() {
		Init.init();
		DistExecutor.unsafeRunWhenOn(Dist.CLIENT, () -> MTRClient::init);
	}
}
