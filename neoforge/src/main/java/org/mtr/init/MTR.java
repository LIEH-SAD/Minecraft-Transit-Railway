package org.mtr.init;

import net.neoforged.api.distmarker.Dist;
import net.neoforged.bus.api.IEventBus;
import net.neoforged.fml.ModContainer;
import net.neoforged.fml.common.Mod;
import net.neoforged.fml.loading.FMLEnvironment;
import org.mtr.mod.Init;

@Mod(Init.MOD_ID)
public final class MTR {

	public MTR(IEventBus modEventBus, ModContainer modContainer) {
		Init.init();
		if (FMLEnvironment.getDist() == Dist.CLIENT) {
			MTRClient.init(modContainer);
		}
	}
}