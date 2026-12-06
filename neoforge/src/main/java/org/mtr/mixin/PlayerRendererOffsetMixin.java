package org.mtr.mixin;

import net.minecraft.client.Minecraft;
import net.minecraft.client.player.AbstractClientPlayer;
import net.minecraft.client.renderer.entity.state.AvatarRenderState;
import net.minecraft.world.entity.Entity;
import net.minecraft.world.phys.Vec3;
import org.mtr.mapping.mapper.EntityHelper;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

@Mixin(net.minecraft.client.renderer.entity.player.AvatarRenderer.class)
public abstract class PlayerRendererOffsetMixin {

	@Inject(method = "getRenderOffset(Lnet/minecraft/client/renderer/entity/state/AvatarRenderState;)Lnet/minecraft/world/phys/Vec3;", at = @At(value = "RETURN"), cancellable = true)
	public void getRenderOffset(AvatarRenderState avatarRenderState, CallbackInfoReturnable<Vec3> callbackInfoReturnable) {
		final Entity entity = Minecraft.getInstance().level == null ? null : Minecraft.getInstance().level.getEntity(avatarRenderState.id);
		if (entity instanceof AbstractClientPlayer && EntityHelper.HIDDEN_PLAYERS.stream().anyMatch(uuid -> uuid.equals(entity.getUUID()))) {
			callbackInfoReturnable.setReturnValue(new Vec3(0, -1000, 0));
		}
	}
}
